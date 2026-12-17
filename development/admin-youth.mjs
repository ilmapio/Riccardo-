export async function mountYouthAdmin(client, root) {
 const {data:{user},error}=await client.auth.getUser();
 if(error || user?.app_metadata?.role!=='admin') throw Error('Accesso negato');
 const el=(tag,value)=>{const n=document.createElement(tag);if(value!==undefined)n.textContent=String(value);return n};
 async function refresh(){
 const {data, error}=await client.from('youth_assessments').select('*').order('created_at',{ascending:false});
 if(error)throw error;
 root.replaceChildren(el('h2','Giovani calciatori'),el('p','Da valutare: '+data.filter(x=>!x.reviewed).length));
 for(const x of data){
 const section=el('details');section.append(el('summary', [x.customer_code,x.first_name,x.last_name,x.reviewed?'Valutata':'Da valutare'].filter(Boolean).join(' — ')));
 for(const [label,key] of Object.entries({'Città':'city','Età':'age','Ruolo':'position','Squadra':'team','Campionato':'league','Email':'email'}))section.append(el('p',label+': '+x[key]));
 const play=el('button','Riproduci video');play.onclick=async()=>{try{const {data,error}=await client.storage.from('assessment-videos').createSignedUrl(x.video_path,300);if(error)throw error;const video=el('video');video.controls=true;video.src=data.signedUrl;play.replaceWith(video)}catch(e){section.append(el('p',e.message))}};section.append(play);
 const reply=el('a','Rispondi via email');reply.href='mailto:'+encodeURIComponent(x.email);section.append(reply);
 const review=el('button',x.reviewed?'Da valutare':'Segna valutata');review.onclick=async()=>{const {error}=await client.from('youth_assessments').update({reviewed:!x.reviewed}).eq('id',x.id);if(error)section.append(el('p',error.message));else await refresh()};section.append(review);root.append(section);
 }
 }
 await refresh();
}
