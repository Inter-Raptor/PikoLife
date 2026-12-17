class PikoCard extends HTMLElement {
  constructor(){
    super()
    this.receive=async e=>{
      if(e.origin!==location.origin||e.source!==this.frame?.contentWindow||!this.h)return
      if(e.data?.format10)return this.applyFormat(e.data.format10)
      if(e.data?.height5){return}
      if(e.data?.pikoReady){this.listening=true;this.applyFormat(this.format);this.update(true);return}
      let value=e.data?.piko
      if(typeof value!=='string'||value.length>255||!this.h.states[this.idSave])return
      try{
        await this.h.callService("input_text","set_value",{entity_id:this.idSave,value})
      }catch{this.update(true,"Échec de sauvegarde · vérifie tes droits")}
    }
  }
  connectedCallback(){this.obs=new ResizeObserver(()=>{if(this.format==="auto")this.applyFormat("auto")});this.obs.observe(this);window.addEventListener("message",this.receive)}
  disconnectedCallback(){this.obs?.disconnect();this.previous=null;window.removeEventListener("message",this.receive)}
  setConfig(config){
    this.remote=config.telecommande===true
    this.previous=null
    const id=config.entity||'input_text.piko'
    if(this.idSave!==id&&this.frame){this.frame.remove();this.frame=null;this.listening=false}
    this.idSave=id
    this.style.display='block'
    this.format=config.format||this.format||'1:1'
    if(!['1:1','1:2','2:1','auto'].includes(this.format))throw Error('Format Piko inconnu')
    if(!/^input_text\.\w+$/.test(this.idSave))throw Error('Choisis une entité input_text')
    if(!this.frame){
      this.frame=document.createElement('iframe')
      this.frame.title='PikoLife'
      this.frame.style='width:100%;aspect-ratio:1;height:auto;max-width:620px;margin:auto;display:block;border:0;border-radius:22px'
      this.frame.src='/local/piko.html?v=12&format='+encodeURIComponent(this.format)+'#ha'
      this.append(this.frame)
    }
    this.applyFormat(this.format)
    this.update(true)
  }
  applyFormat(f){
    if(!this.frame||!['1:1','1:2','2:1','auto'].includes(f))return
    this.format=f
    let shape=f==='auto'?(this.clientWidth>=720?'2:1':this.clientWidth<340?'1:2':'1:1'):f
    this.frame.style.aspectRatio=shape.replace(':',' / ')
    this.frame.style.maxWidth=shape==='2:1'?'1240px':shape==='1:2'?'440px':'620px'
    if(this.listening)this.frame.contentWindow?.postMessage({format10:f},location.origin)
  }
  set hass(value){this.h=value;this.update()}
  update(force=false,error=''){
    if(!this.h||!this.frame)return
    if(this.remote){
      const stamps=['rouge','jaune','vert','bleu','menu'].map(k=>this.h.states['input_button.piko_'+k]?.state)
      const prev=this.previous
      this.previous=stamps
      if(prev&&this.listening&&this.isConnected&&!document.hidden)stamps.forEach((v,key3)=>{
        if(v!==prev[key3]&&prev[key3]!==undefined&&prev[key3]!=='unavailable'&&Number.isFinite(Date.parse(v)))
          this.frame.contentWindow?.postMessage({key3},location.origin)
      })
    }
    let obj=this.h.states[this.idSave],state=obj?.state,dark=this.h.states['sun.sun']?.state==='below_horizon'
    if(!obj||['unknown','unavailable'].includes(state)){state='?';error='Entité indisponible · '+this.idSave}
    else if(obj.attributes.max<255){state='?';error='Règle la longueur maximale sur 255'}
    let signature=JSON.stringify([state,dark])
    if(force||signature!==this.last){
      this.last=signature
      this.frame.contentWindow?.postMessage({state,dark,error},location.origin)
    }
  }
  getCardSize(){return 10}
}
if(!customElements.get('piko-card'))customElements.define('piko-card',PikoCard)
