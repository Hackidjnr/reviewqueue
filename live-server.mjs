// Dependency-free static server for the live frontend. RPC calls go directly to
// the fixed public Onyx HTTPS endpoint, never browser-facing localhost services.
import http from 'node:http';import {readFile} from 'node:fs/promises';
const routes=new Map([['/','index.html'],['/index.html','index.html'],['/demo.html','demo.html'],['/styles.css','styles.css'],['/app.mjs','app.mjs'],['/chain.mjs','chain.mjs'],['/proto.mjs','proto.mjs'],['/read-expression.mjs','read-expression.mjs']]);
const types={html:'text/html; charset=utf-8',css:'text/css; charset=utf-8',mjs:'text/javascript; charset=utf-8'};const port=Number(process.env.PORT||3200);
http.createServer(async(req,res)=>{try{const file=routes.get(new URL(req.url,'http://localhost').pathname);if(!file){res.writeHead(404,{'content-type':'text/plain'});res.end('Not found');return}const body=await readFile(new URL('./live/'+file,import.meta.url));res.writeHead(200,{'content-type':types[file.split('.').at(-1)],'x-content-type-options':'nosniff','cache-control':'no-cache'});res.end(body)}catch{res.writeHead(500);res.end('File unavailable')}}).listen(port,'0.0.0.0',()=>console.log('ReviewQueue live Onyx frontend on port '+port));
