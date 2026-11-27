import http from 'node:http';
import {readFile} from 'node:fs/promises';
const port=Number(process.env.PORT||3000);
const realm='gno.land/r/reviewqueue_demo/reviewqueue';
http.createServer(async(req,res)=>{
 try{
  if(req.url==='/api/realm'){
   const data=realm+':';
   const url='http://127.0.0.1:26657/abci_query?path='+encodeURIComponent(JSON.stringify('vm/qrender'))+'&data=0x'+Buffer.from(data).toString('hex');
   const r=await fetch(url,{signal:AbortSignal.timeout(10000)});const j=await r.json();const b=j.result?.response?.ResponseBase;
   const ok=!!b&&!b.Error;
   res.writeHead(ok?200:503,{'content-type':'application/json','cache-control':'no-store'});
   res.end(JSON.stringify({ok,network:'local-devnet',realm,note:ok?'The Gno realm is loaded on the local development chain. The polished interface is a separate browser sandbox; it does not send transactions. No public testnet deployment yet.':'The local realm could not be queried.',render:ok&&b.Data?Buffer.from(b.Data,'base64').toString():null}));return;
  }
  if(req.url==='/'||req.url==='/index.html'){
   res.writeHead(200,{'content-type':'text/html; charset=utf-8','x-content-type-options':'nosniff'});res.end(await readFile(new URL('./web/index.html',import.meta.url)));return;
  }
  res.writeHead(404);res.end('Not found');
 }catch{res.writeHead(503,{'content-type':'application/json'});res.end(JSON.stringify({ok:false,note:'Local chain not running. Start gnodev using the README.'}));}
}).listen(port,'0.0.0.0',()=>console.log(`ReviewQueue website listening on ${port}`));
