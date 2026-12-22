class PuikoFamily extends HTMLElement {
  setConfig(config) {
    const edition=config.edition||'plus'
    if(!['classic','plus'].includes(edition))throw Error('edition: classic / plus')
    if(this.edition&&this.edition!==edition)throw Error('Recharge la carte après un changement d’édition.')
    this.edition=edition
    this.shape=config.format||'1:1'
    if(!['1:1','1:2','2:1'].includes(this.shape))this.shape='1:1'
    this.rev??=-1
    this.pending??={}
    this.slot??=null
    this.start()
  }
  set hass(v){this.h=v;this.start()}
  connectedCallback(){this.start()}
  disconnectedCallback(){clearInterval(this.timer);this.timer=null}
  start(){
    if(!this.isConnected||!this.h||!this.edition||this.timer)return
    if(!this.msg){
      this.msg=document.createElement('div')
      this.msg.style.cssText='font:12px system-ui;text-align:center;padding:5px'
      this.append(this.msg)
    }
    this.timer=setInterval(()=>this.sync(),5000)
    this.sync()
  }
  addButton(name,fn){
    const b=document.createElement('button');b.textContent=name;b.onclick=fn
    b.style.cssText='margin-left:8px;cursor:pointer;border:none;background:#ffcf52;color:#153e40;padding:5px 9px;border-radius:10px'
    this.msg.append(b)
  }
  status(){
    this.msg.textContent='✓ Famille synchronisée'
    if(!Object.keys(this.data).length)this.addButton('Copier ma famille locale',()=>this.migrate())
  }
  migrate(){
    const plus=this.edition==='plus'
    const match=plus?/^puiko\.(guard|(?:pet|mail|net|info)\.[\w-]+)$/:/^(piko-v1|classique\.(guard|(?:info|pet)\.[\w-]+))$/
    const copy={}
    for(const k of Object.keys(localStorage))if(match.test(k)&&!k.endsWith('-previous'))copy[k]=localStorage.getItem(k)
    if(!plus&&!copy['piko-v1']&&localStorage.getItem('classique.ha'))copy['piko-v1']=localStorage.getItem('classique.ha')
    if(!Object.keys(copy).some(k=>k.includes('.pet.')||k==='piko-v1'))return alert('Aucune famille locale sur cette adresse. Importe les JSON depuis le jeu.')
    if(!confirm('Copier les animaux et leurs données privées dans Home Assistant ? Les utilisateurs autorisés auront accès aux courriers et aux clés de connexion. Ferme ensuite les anciennes cartes.'))return
    this.pending=copy;this.reload=true;this.sync()
  }
  open(){
    const plus=this.edition==='plus', el=document.createElement('iframe')
    this.frame?.remove()
    this.frame=el
    el.title=plus?'Puiko+':'Puiko Classique'
    el.style.cssText='border:0;width:100%;display:block;aspect-ratio:'+this.shape.replace(':','/')+';border-radius:20px'
    el.puikoBridge={
      values:{...this.data},slot:this.slot,
      flush:async()=>{for(let i=0;i<60;i++){if(this.conflict||el!==this.frame)throw Error("Synchronisation interrompue");await this.sync();if(!this.running&&!this.failed&&!Object.keys(this.pending).length)return;await new Promise(r=>setTimeout(r,150))}throw Error("Sauvegarde en attente")},
      write:(k,v)=>{
        if(el!==this.frame||this.conflict)return
        this.pending[k]=v;this.msg.textContent='Enregistrement…'
        clearTimeout(this.t);this.t=setTimeout(()=>this.sync(),80)
      },
      select:id=>{if(el===this.frame)this.slot=id},
      restart:()=>{if(el===this.frame){this.reload=true;this.sync()}}
    }
    el.src='/local/puiko/Puiko-'+(plus?'Plus':'Classique')+'.html?format='+encodeURIComponent(this.shape)+'#family'
    this.append(el)
  }
  async sync(){
    if(this.running||this.conflict)return
    if(!this.reload&&!Object.keys(this.pending).length&&this.frame?.puikoBridge?.busy?.())return
    this.running=true
    const changes=this.pending
    this.pending={}
    const write=Object.keys(changes).length>0
    try{
      const answer=await this.h.callWS({type:'puiko/family',edition:this.edition,revision:this.rev,...(write?{changes}:{})})
      if(answer.data){
        const expected={...this.data}
        for(const [k,v] of Object.entries(changes))if(v===null)delete expected[k];else expected[k]=v
        const differences=[...new Set([...Object.keys(expected),...Object.keys(answer.data)])].filter(k=>expected[k]!==answer.data[k])
        if(differences.some(k=>k in this.pending))throw {code:'conflict'}
        this.data=answer.data;this.rev=answer.rev
        if(!this.frame||differences.length)this.reload=true
      }
      if(!Object.keys(this.pending).length){
        if(this.reload){this.reload=false;this.open()}
        if(answer.data||write||this.failed)this.status()
      }
      this.failed=false
    }catch(e){
      this.pending={...changes,...this.pending}
      this.failed=true
      if(e.code==='conflict'||e.code==='invalid'){
        this.conflict=true
        this.msg.textContent=e.code==='conflict'?'Conflit entre écrans. Changements locaux non enregistrés.':'Données refusées. Exporte ta partie.'
        this.addButton('Recharger depuis HA',()=>{if(confirm('Abandonner les changements locaux non enregistrés ?')){this.pending={};this.conflict=false;this.rev=-1;this.reload=true;this.sync()}})
      }else this.msg.textContent='Synchronisation suspendue · '+(e.message||'vérifie la connexion et les droits HA')
    }finally{
      this.running=false
      if(!this.failed&&Object.keys(this.pending).length)setTimeout(()=>this.sync(),0)
    }
  }
  getCardSize(){return 9}
}
if(!customElements.get('puiko-famille'))customElements.define('puiko-famille',PuikoFamily)
