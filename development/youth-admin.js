export async function mountYouthAdmin(client, root) {
 const {data:{user},error}=await client.auth.getUser();
 if(error||user?.app_metadata?.role!=='admin') throw Error('Accesso negato');
 const {data, error:err}=await client.from('youth_assessments').select('*').order('created_at',{ascending:false});
 if(err) throw err;
 root.replaceChildren();
 const heading=document.createElement('h2'); heading.textContent='Giovani calciatori — da valutare: '+data.filter(x=>!x.reviewed).length; root.append(heading);
 for(const item of data){
 const section=document.createElement('section');
 for(const [label,key] of Object.entries({'Codice cliente':'customer_code','Nome':'first_name','Cognome':'last_name','Città':'city','Età':'age','Ruolo':'position','Squadra':'team','Campionato':'league','Email':'email'})){
 const p=document.createElement('p');p.textContent=label+': '+(item[key]??'');section.append(p);}
 const play=document.createElement('button');play.textContent='Riproduci video';play.onclick=async()=>{const {data:v,error:e}=await client.storage.from('assessment-videos').createSignedUrl(item.video_path,300);if(e){alert(e.message);return;}const video=document.createElement('video');video.controls=true;video.src=v.signedUrl;video.style.maxWidth='100%';play.replaceWith(video);};section.append(play);
 const reply=document.createElement('a');reply.textContent='Rispondi via email';reply.href='mailto:'+encodeURIComponent(item.email);section.append(reply);
 const review=document.createElement('button');review.textContent=item.reviewed?'Valutata':'Segna come valutata';review.disabled=item.reviewed;review.onclick=async()=>{const {error:e}=await client.from('youth_assessments').update({reviewed:true}).eq('id',item.id);if(e){alert(e.message);return;}await mountYouthAdmin(client,root);};section.append(review);root.append(section);
 }
}