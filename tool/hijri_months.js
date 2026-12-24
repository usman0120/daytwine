// Month lengths of the Umm al-Qura calendar from the ICU data in Node.
const f=new Intl.DateTimeFormat('en-u-ca-islamic-umalqura-nu-latn',{year:'numeric',month:'numeric',day:'numeric',timeZone:'UTC'});
const at=t=>{const p=Object.fromEntries(f.formatToParts(t).map(x=>[x.type,x.value]));return[+p.year,+p.month,+p.day]};
let t=Date.UTC(2017,8,1);while(!(at(t)[0]===1439&&at(t)[1]===1&&at(t)[2]===1))t+=864e5;
const first=new Date(t).toISOString().slice(0,10),out=[];let start=t;
for(let y=1439;y<=1500;y++){let s='';for(let m=1;m<=12;m++){let n=start+29*864e5;let a=at(n);if(a[2]!==1)n+=864e5;a=at(n);if(a[2]!==1)throw y+'/'+m;s+=(n-start)/864e5===30?'1':'0';start=n}out.push(s)}
console.log(first,out.length);console.log(out.join('\n'));
const c=Date.UTC(2027,0,26);console.log(at(c),at(Date.UTC(2027,1,8)),process.versions.icu);
