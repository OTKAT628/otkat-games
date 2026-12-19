const video=document.querySelector("#video"), cameraSelect=document.querySelector("#cameraSelect"), look=document.querySelector("#look"), message=document.querySelector("#message"), capability=document.querySelector("#capability");
const iso=document.querySelector("#iso"), shutter=document.querySelector("#shutter"), zoom=document.querySelector("#zoom");
let stream=null, track=null, caps={};
const filters={none:"none",warm:"sepia(.22) saturate(1.12) hue-rotate(-8deg)",fade:"saturate(.72) contrast(.88) brightness(1.08)",mono:"grayscale(1) contrast(1.08)",cinema:"contrast(1.2) saturate(1.12) sepia(.12)",retro:"sepia(.28) contrast(1.12) saturate(.8)"};
function say(s){message.textContent=s}
async function start(deviceId){
  try{
    if(stream)stream.getTracks().forEach(t=>t.stop());
    const videoConstraints={width:{ideal:1920},height:{ideal:1080},...(deviceId?{deviceId:{exact:deviceId}}:{facingMode:{ideal:"environment"}})};
    stream=await navigator.mediaDevices.getUserMedia({audio:false,video:videoConstraints});
    video.srcObject=stream;track=stream.getVideoTracks()[0];await video.play();
    const settings=track.getSettings();caps=track.getCapabilities?track.getCapabilities():{};
    const devices=await navigator.mediaDevices.enumerateDevices();
    const cameras=devices.filter(d=>d.kind==="videoinput");
    const current=settings.deviceId;
    cameraSelect.innerHTML="";
    cameras.forEach((d,i)=>{const o=document.createElement("option");o.value=d.deviceId;o.textContent=d.label||"Camera "+(i+1);o.selected=d.deviceId===current;cameraSelect.append(o)});
    configureControl(iso,"iso", "isoValue","isoHint");
    configureControl(shutter,"exposureTime","shutterValue","shutterHint");
    const z=caps.zoom;if(z){zoom.min=z.min;zoom.max=z.max;zoom.step=z.step||.1;zoom.disabled=false}else zoom.disabled=true;
    capability.textContent=settings.width+"×"+settings.height;
    say("Camera ready. Hardware controls shown only when supported.");
    applyLook();
  }catch(e){say("Camera unavailable: "+e.message+" — use HTTPS or localhost and allow camera permission.");capability.textContent="Camera unavailable"}
}
function configureControl(input,key,valueId,hintId){
 const range=caps[key],value=document.getElementById(valueId),hint=document.getElementById(hintId);
 if(range&&typeof range.min==="number"&&typeof range.max==="number"){
   input.min=range.min;input.max=range.max;input.step=range.step||1;input.value=range.min;input.disabled=false;value.textContent=input.value;hint.textContent="Reported by browser; availability may vary by device";
 }else{input.disabled=true;value.textContent="Auto";hint.textContent="Not exposed by this browser/camera"}
}
async function applyConstraint(key,val){
 if(!track||!caps[key])return;
 try{await track.applyConstraints({advanced:[{[key]:Number(val)}]});say(key+" set to "+val)}catch(e){say("Camera rejected "+key+" setting: "+e.message)}
}
function applyLook(){video.style.filter=filters[look.value]||"none";document.querySelector("#viewLabel").textContent=look.options[look.selectedIndex].text.toUpperCase()}
cameraSelect.addEventListener("change",e=>start(e.target.value));
look.addEventListener("change",applyLook);
iso.addEventListener("input",()=>{document.querySelector("#isoValue").textContent=iso.value;applyConstraint("iso",iso.value)});
shutter.addEventListener("input",()=>{document.querySelector("#shutterValue").textContent=shutter.value;applyConstraint("exposureTime",shutter.value)});
zoom.addEventListener("input",()=>{document.querySelector("#zoomValue").textContent=Number(zoom.value).toFixed(1)+"×";applyConstraint("zoom",zoom.value)});
document.querySelector("#capture").addEventListener("click",()=>{
 if(!track)return;
 const canvas=document.querySelector("#canvas"),settings=track.getSettings();
 canvas.width=settings.width||video.videoWidth;canvas.height=settings.height||video.videoHeight;
 const ctx=canvas.getContext("2d");ctx.filter=filters[look.value]||"none";ctx.drawImage(video,0,0,canvas.width,canvas.height);
 canvas.toBlob(blob=>{if(!blob)return;const url=URL.createObjectURL(blob),a=document.createElement("a");a.href=url;a.download="otkat-camera-"+Date.now()+".jpg";a.click();URL.revokeObjectURL(url);say("Photo exported. Browser version saves the selected look; original-preserving capture is planned for native apps.")},"image/jpeg",.94);
});
if("serviceWorker"in navigator)navigator.serviceWorker.register("sw.js").catch(()=>{});
if(navigator.mediaDevices?.getUserMedia)start();else say("This browser does not support camera access.");
