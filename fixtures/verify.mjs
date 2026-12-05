// Checks the fixture generator and checked-in JSON, not Flutter or live Monzo.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {generate} from './generate.mjs';

const data = generate(20261205, 100000);
const load = name => JSON.parse(readFileSync(new URL(name, import.meta.url), 'utf8'));
const serial = value => JSON.parse(JSON.stringify(value));
assert.deepEqual(load('edge-cases.json'), serial(data.cases));
assert.deepEqual(load('sync.json'), serial(data.sync));
assert.deepEqual(load('catalog.json'), {seed:data.seed,as_of:data.as_of,timezone:data.timezone,categories:data.categories,mapping:data.mapping});
assert.equal(data.history.transactions.length,9370);
assert.equal(data.stress.transactions.length,100000);
for (const set of [data.history, data.stress]) {
  assert.equal(new Set(set.transactions.map(t => t.id)).size, set.transactions.length);
  for (const t of set.transactions) {
    assert(Number.isSafeInteger(t.amount));
    assert(Number.isFinite(Date.parse(t.created)));
  }
}
const fmt = new Intl.DateTimeFormat('en-CA',{timeZone:data.timezone,year:'numeric',month:'2-digit',day:'2-digit'});
function localDate(timestamp) {
  const p=Object.fromEntries(fmt.formatToParts(new Date(timestamp)).map(x=>[x.type,x.value]));
  return p.year+'-'+p.month+'-'+p.day;
}
function bounds(key,day){
  const [y,m]=key.split('-').map(Number);
  const start=(year,month)=>new Date(Date.UTC(year,month-1,Math.min(day,new Date(Date.UTC(year,month,0)).getUTCDate()))).toISOString().slice(0,10);
  return [start(y,m),m===12?start(y+1,1):start(y,m+1)];
}
for(const c of data.cases){
  const [start,end]=bounds(c.expected.period,c.settings.budget_start_day);
  let income=0, ignored=0;
  const actual={LIVING:0,FUN:0,SAVING:0};
  for(const t of c.response.transactions){
    const date=localDate(t.created);
    if(date<start||date>=end||t.currency!=='GBP')continue;
    if(t.category==='income')income+=t.amount;
    else if(data.mapping[t.category])actual[data.mapping[t.category]]-=t.amount;
    else ignored++;
  }
  assert.equal(income,c.expected.income,c.name);
  assert.deepEqual(actual,c.expected.actual,c.name);
  if(c.expected.ignored!==undefined)assert.equal(ignored,c.expected.ignored,c.name);
  if(c.expected.targets && typeof c.expected.targets==='object'){
    for(const k of Object.keys(actual))assert.equal(income*c.settings.ratios_bp[k]/10000,c.expected.targets[k],c.name);
  }
  if(c.expected.progress){
    for(const k of Object.keys(actual)){
      assert.equal(actual[k]>0?'∞%':actual[k]<0?'−∞%':'—',c.expected.progress[k],c.name);
    }
  }
}
const cache = new Map();
for(const page of [data.sync.initial,data.sync.page_2,data.sync.page_3]){
  assert(page.transactions.length<=100);
  for(const t of page.transactions)cache.set(t.id,t);
}
assert.equal(cache.size,data.sync.expected.unique_after_pages);
for(const t of data.sync.update.transactions)cache.set(t.id,t);
assert.equal(cache.size,data.sync.expected.unique_after_update);
assert.equal(cache.get(data.sync.expected.corrected_id).amount,data.sync.expected.corrected_amount);
assert.equal(cache.get(data.sync.expected.corrected_id).category,data.sync.expected.corrected_category);
console.log('PASS: deterministic fixture snapshots, history/stress IDs, '+data.cases.length+' financial scenarios and sync upserts.');
