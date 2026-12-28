'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const html = fs.readFileSync(__dirname + '/pairing.html', 'utf8');
const elements = Object.fromEntries([...html.matchAll(/ id="([^"]+)"/g)].map(([,id]) =>
  [id, {setAttribute(k,v){this[k]=v}, addEventListener(k,fn){this[k]=fn}}]));
elements.n.value = '2';
vm.runInNewContext(html.match(/<script>([\s\S]*?)<\/script>/)[1], {
  document: {getElementById: id => elements[id]}
}, {timeout: 2000});
for (const cross of [false,true]) {
  elements[cross?'cross':'aligned'].onclick();
  for(let n=1;n<=6;n++){
    elements.n.value=String(n);
    elements.n.input();
    const svg=elements.chart.innerHTML;
    const shared=cross && n%2===1;
    const marks=[...svg.matchAll(/<circle class="mark"[^>]*>/g)];
    assert.equal(marks.length,2*n-Number(shared));
    assert.equal(new Set(marks.map(m=>m[0].match(/cx=".*?" cy=".*?"/)[0])).size,marks.length);
    assert.equal(svg.includes('AD + BC'),shared);
    assert.equal(elements.result.textContent.includes('مشترک'),shared);
    const rows=[...elements.coords.innerHTML.matchAll(/<tr>(.*?)<\/tr>/g)];
    assert.equal(rows.length,2*n);
    rows.forEach(([,row],i)=>{
      const [pair,...xyz]=[...row.matchAll(/<td>(.*?)<\/td>/g)].map(m=>m[1]);
      const t=(i%n+1)/(n+1);
      const left=i<n;
      assert.equal(pair,(cross?['AD','BC']:['AC','BD'])[Number(!left)]);
      const expected=[cross?(left?t:1-t)*10:(left?0:10),6*t,2+6*t];
      xyz.forEach((v,j)=>assert.ok(Math.abs(Number(v)-expected[j])<=0.00051));
      assert.equal(xyz.length,3);
    });
  }
}
elements.aligned.onclick();
assert.equal(elements.chart.innerHTML.includes('AD + BC'),false);
console.log('12 configurations passed, including 84 rows and mode reset.');
