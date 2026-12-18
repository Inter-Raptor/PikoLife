using System;
using System.IO;
using System.Drawing;
using System.Windows.Forms;
using System.Threading;
using Microsoft.Web.WebView2.WinForms;
using Microsoft.Web.WebView2.Core;

class PikoWidget : Form {
    readonly WebView2 web = new WebView2();
    readonly string folder = AppDomain.CurrentDomain.BaseDirectory;
    readonly string saved = Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"position.txt");
    readonly NotifyIcon tray = new NotifyIcon();
    readonly ContextMenuStrip menu = new ContextMenuStrip();
    readonly Panel bar = new Panel();
    Point grab;
    bool dragging;
    int side = 400;
    string shape = "1:1";
    const int strip = 30;
    Button pin;
    [STAThread] static void Main(){
        bool first;
        using(var mutex=new Mutex(true,@"Local\PikoLifeWidgetV12",out first)){
            if(!first){ MessageBox.Show("PikoLife est déjà ouvert. Clique sur son icône près de l’horloge.","PikoLife");return; }
            Application.EnableVisualStyles();
            Application.SetCompatibleTextRenderingDefault(false);
            Application.Run(new PikoWidget());
        }
    }
    Button Tool(string title,string hint,EventHandler action){
        Button b=new Button();
        b.FlatStyle=FlatStyle.Flat; b.FlatAppearance.BorderSize=0;
        b.FlatAppearance.MouseOverBackColor=Color.FromArgb(43,101,96);
        b.ForeColor=Color.White; b.BackColor=bar.BackColor;
        b.Font=new Font("Segoe UI",10,FontStyle.Bold);
        b.Size=new Size(35,strip); b.Dock=DockStyle.Right;
        b.Text=title; b.TabStop=false; b.AccessibleName=hint;
        tips.SetToolTip(b,hint); b.Click+=action;
        bar.Controls.Add(b); b.BringToFront(); return b;
    }
    readonly ToolTip tips=new ToolTip();
    void Fit(){
        var r=Screen.FromPoint(Location).WorkingArea;
        int x=shape=="2:1"?2:1,y=shape=="1:2"?2:1;
        int a=Math.Min(side,Math.Min(r.Width/x,(r.Height-strip)/y));
        ClientSize=new Size(x*a,y*a+strip);
        Left=Math.Max(r.Left,Math.Min(Left,r.Right-Width));
        Top=Math.Max(r.Top,Math.Min(Top,r.Bottom-Height));
    }
    void Change(int delta){
        side=Math.Max(280,Math.Min(780,side+delta)); Fit();
    }
    void RestoreWidget(){
        Show(); WindowState=FormWindowState.Normal; Activate(); Fit();
    }
    void TogglePin(){
        TopMost=!TopMost;pin.Text=TopMost?"◆":"◇";
        pin.ForeColor=TopMost?Color.Gold:Color.White;
    }
    void Save(){
        if(WindowState!=FormWindowState.Normal)return;
        try{ File.WriteAllLines(saved,new[]{Left.ToString(),Top.ToString(),side.ToString(),TopMost.ToString(),shape}); }
        catch(IOException){}catch(UnauthorizedAccessException){}
    }
    public PikoWidget(){
        Text="PikoLife";Icon=Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        FormBorderStyle=FormBorderStyle.None; StartPosition=FormStartPosition.Manual;
        BackColor=Color.FromArgb(18,60,59);bar.BackColor=BackColor;
        var area=Screen.PrimaryScreen.WorkingArea;
        Location=new Point(area.Right-420,area.Bottom-450);
        bool pinned=false;
        try{
            var p=File.ReadAllLines(saved);
            if(p.Length==5){
                Location=new Point(int.Parse(p[0]),int.Parse(p[1]));
                side=Math.Max(280,Math.Min(780,int.Parse(p[2])));
                pinned=bool.Parse(p[3]);
                if(p[4]=="1:2"||p[4]=="2:1")shape=p[4];
            }
        }catch(Exception){}
        web.Dock=DockStyle.Fill;web.DefaultBackgroundColor=BackColor;
        Controls.Add(web);bar.Dock=DockStyle.Top;bar.Height=strip;Controls.Add(bar);
        Tool("×","Fermer PikoLife",delegate{Close();});
        Tool("—","Masquer près de l’horloge",delegate{Save();Hide();});
        pin=Tool("◇","Toujours au premier plan",delegate{TogglePin();});
        if(pinned)TogglePin();
        Tool("+","Agrandir",delegate{Change(40);});
        Tool("−","Réduire",delegate{Change(-40);});
        Label title=new Label{Text="  ⠿  PikoLife",ForeColor=Color.FromArgb(200,246,209),Font=new Font("Segoe UI",10,FontStyle.Bold),Dock=DockStyle.Fill,TextAlign=ContentAlignment.MiddleLeft,Cursor=Cursors.SizeAll};
        bar.Controls.Add(title);title.BringToFront();
        title.MouseDown+=delegate(object s,MouseEventArgs e){if(e.Button==MouseButtons.Left){grab=e.Location;dragging=true;title.Capture=true;}};
        title.MouseMove+=delegate(object s,MouseEventArgs e){if(dragging)Location=new Point(Cursor.Position.X-grab.X,Cursor.Position.Y-grab.Y);};
        title.MouseUp+=delegate{dragging=false;title.Capture=false;Fit();Save();};
        title.MouseCaptureChanged+=delegate{dragging=false;};
        menu.Items.Add("Afficher PikoLife",null,delegate{RestoreWidget();});
        menu.Items.Add("Recentrer",null,delegate{RestoreWidget();var r=Screen.PrimaryScreen.WorkingArea;Location=new Point(r.Left+(r.Width-Width)/2,r.Top+(r.Height-Height)/2);Fit();});
        menu.Items.Add("Premier plan • activer ou désactiver",null,delegate{TogglePin();});
        menu.Items.Add("Quitter",null,delegate{Close();});
        title.ContextMenuStrip=menu;
        tray.Icon=Icon;tray.Text="PikoLife";tray.ContextMenuStrip=menu;
        tray.MouseClick+=delegate(object s,MouseEventArgs e){if(e.Button==MouseButtons.Left)RestoreWidget();};
        tray.Visible=true;
        FormClosing+=delegate{Save();tray.Visible=false;tray.Dispose();};
        Shown+=OpenGame;Fit();
    }
    bool updating;
    async void UpdateGame(string version){
        if(updating || !System.Text.RegularExpressions.Regex.IsMatch(version,@"^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$")) return;
        if(MessageBox.Show(this,"Installer PikoLife "+version+" depuis GitHub ? Le jeu va se recharger. Le profil sera conservé.","PikoLife",MessageBoxButtons.YesNo)!=DialogResult.Yes)return;
        updating=true;
        string path=Path.Combine(folder,"Jeu","piko.html");
        string tmp=path+".new";
        try{
            System.Net.ServicePointManager.SecurityProtocol=System.Net.SecurityProtocolType.Tls12;
            string url="https://github.com/Inter-Raptor/PikoLife/releases/download/v"+version+"/";
            using(var client=new System.Net.WebClient()){
                client.Headers["User-Agent"]="PikoLife-Widget";
                string hash=(await client.DownloadStringTaskAsync(new Uri(url+"piko.html.sha256"))).Trim().Split(' ')[0];
                await client.DownloadFileTaskAsync(new Uri(url+"piko.html"),tmp);
                using(var sha=System.Security.Cryptography.SHA256.Create())
                using(var file=File.OpenRead(tmp)){
                    string got=BitConverter.ToString(sha.ComputeHash(file)).Replace("-","").ToLowerInvariant();
                    if(hash!=got)throw new IOException("Empreinte invalide.");
                }
            }
            if(IsDisposed)return;
            File.Replace(tmp,path,path+".bak");
            web.CoreWebView2.Reload();
        }catch(Exception e){
            if(!IsDisposed)MessageBox.Show(this,"Mise à jour interrompue. Utilise le ZIP si nécessaire.\n"+e.Message,"PikoLife");
        }finally{updating=false;try{File.Delete(tmp);}catch(IOException){}}
    }
    async void OpenGame(object sender,EventArgs args){
        try{
            var env=await CoreWebView2Environment.CreateAsync(null,Path.Combine(folder,"Profil"));
            if(IsDisposed)return;
            await web.EnsureCoreWebView2Async(env);
            var core=web.CoreWebView2;
            core.Settings.AreDefaultContextMenusEnabled=false;
            core.Settings.IsZoomControlEnabled=false;
            core.Settings.IsStatusBarEnabled=false;
            core.Settings.AreDevToolsEnabled=false;
            web.AllowExternalDrop=false;
            core.SetVirtualHostNameToFolderMapping("piko.example",Path.Combine(folder,"Jeu"),CoreWebView2HostResourceAccessKind.Deny);
            const string page="https://piko.example/piko.html";
            core.NavigationStarting+=delegate(object o,CoreWebView2NavigationStartingEventArgs e){e.Cancel=e.Uri!=page;};
            core.NewWindowRequested+=delegate(object o,CoreWebView2NewWindowRequestedEventArgs e){e.Handled=true;};
            core.WebMessageReceived+=delegate(object o,CoreWebView2WebMessageReceivedEventArgs e){
                if(e.Source!=page)return;
                string f=e.TryGetWebMessageAsString();
                if(f=="releases"){System.Diagnostics.Process.Start("https://github.com/Inter-Raptor/PikoLife/releases");return;}
                if(f!=null && f.StartsWith("update:")){UpdateGame(f.Substring(7));return;}
                if(f=="1:1"||f=="1:2"||f=="2:1"||f=="auto"){
                    shape=f=="auto"?"1:1":f;Fit();Save();
                }
            };
            core.Navigate(page);
        }catch(Exception e){
            if(!IsDisposed){MessageBox.Show("Impossible de démarrer le jeu. Vérifie Microsoft Edge WebView2 Runtime.\n"+e.Message,"PikoLife");Close();}
        }
    }
}
