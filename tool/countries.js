const fs=require('fs');const codes=[...new Set(require('zlib').gunzipSync(fs.readFileSync(process.argv[2])).toString().split('\n').filter(Boolean).map(l=>l.split('\t')[3]))].sort();
const en=new Intl.DisplayNames('en',{type:'region'}),ur=new Intl.DisplayNames('ur',{type:'region'});
fs.writeFileSync(process.argv[3],codes.map(c=>[c,en.of(c),ur.of(c)].join('\t')).join('\n')+'\n');console.log(codes.length,en.of('PK'),ur.of('PK'),ur.of('GB'));
