// Synthetic fixtures only. Run with Node 18+; no dependencies or network.
import {mkdirSync,writeFileSync} from 'node:fs';
import {resolve} from 'node:path';
import {pathToFileURL} from 'node:url';
export function generate(seed=20261205, stressCount=100000) {
  // Pure deterministic fixture generator, no network, personal data or credentials.
  let state=seed>>>0, seq=0;
  const rand=()=>{state=(Math.imul(state,1664525)+1013904223)>>>0;return state/4294967296;};
  const int=(a,b)=>a+Math.floor(rand()*(b-a+1));
  const pick=a=>a[int(0,a.length-1)];
  const ms=86400000, iso=n=>new Date(n).toISOString(), at=s=>Date.parse(s);
  const categories={income:"Income",custom_rent:"Rent",groceries:"Groceries",transport:"Transport",bills:"Bills",custom_health:"Health",eating_out:"Eating out",entertainment:"Entertainment",shopping:"Shopping",holidays:"Travel",custom_gifts:"Gifts",custom_house:"House saving",custom_investments:"Investments",custom_emergency:"Emergency fund",custom_doesnt_count:"Doesn't count",general:"General",cash:"Cash",expenses:"Expenses",mondo:"Top-up",custom_personal_care:"Personal care",custom_new:"New category"};
  const mapping={custom_rent:"LIVING",groceries:"LIVING",transport:"LIVING",bills:"LIVING",custom_health:"LIVING",eating_out:"FUN",entertainment:"FUN",shopping:"FUN",holidays:"FUN",custom_gifts:"FUN",custom_personal_care:"FUN",custom_house:"SAVING",custom_investments:"SAVING",custom_emergency:"SAVING"};
  function tx(id,date,amount,category,description,extra={}){
    const t=typeof date==="number"?date:at(date);
    return {id:"tx_fixture_"+id,amount,currency:"GBP",created:iso(t),description,merchant:"merch_fixture_"+description.toLowerCase().replace(/[^a-z0-9]+/g,"_").slice(0,48),category,metadata:{},notes:"",is_load:false,settled:iso(t+ms),...extra};
  }
  const history=[];
  const add=(t,amount,category,description,extra={})=>history.push(tx(String(++seq).padStart(6,"0"),t,amount,category,description,extra));
  const merchants=[
    ["groceries",["FABLE GROCER","ORCHARD MARKET","CORNER SHOP"],150,12500,24],
    ["transport",["CITY BUS","NORTH RAIL","TRAM TICKET"],180,8600,22],
    ["eating_out",["LITTLE BEAN CAFE","FICTIONAL NOODLE BAR","RIVERSIDE KITCHEN"],250,8500,22],
    ["shopping",["WILLOW BOOKS","THREAD STORE","ONLINE SHOP"],499,22000,10],
    ["entertainment",["STUDIO CINEMA","CITY CLIMBING","MUSIC HALL"],450,6800,7],
    ["custom_health",["PHARMACY EXAMPLE","DENTAL STUDIO"],350,12500,4],
    ["custom_personal_care",["BARBER EXAMPLE","SOAP SHOP"],400,5000,4],
    ["custom_gifts",["PAPER AND BOW","FLOWER SHOP"],600,12000,3],
    ["holidays",["COASTAL INN","RAIL TRAVEL"],1500,30000,2],
    ["general",["UNMAPPED PURCHASE"],100,5000,2]
  ];
  const weighted=merchants.flatMap(m=>Array(m[4]).fill(m));
  const start=at("2024-01-01T00:00:00Z"), end=at("2026-12-06T00:00:00Z");
  for(let day=start;day<end;day+=ms){
    const d=new Date(day), y=d.getUTCFullYear(), m=d.getUTCMonth()+1, n=d.getUTCDate(), key=y+"-"+String(m).padStart(2,"0");
    // Salaries vary over time; deliberately missing, shifted and doubled months.
    if(n===25 && key!=="2025-02" && key!=="2025-03" && key!=="2026-11")add(day+8*3600000, y===2024?255000:y===2025?283000:310000,"income","SYNTHETIC PAYROLL",{merchant:null});
    if(key==="2025-01"&&n===31)add(day+8*3600000,283000,"income","EARLY PAYROLL",{merchant:null});
    if(key==="2025-04"&&n===2)add(day+8*3600000,283000,"income","DELAYED PAYROLL",{merchant:null});
    if(n===1)add(day+9*3600000,-95000-(y-2024)*5000,"custom_rent","RENT",{merchant:null});
    if(n===3)add(day+10*3600000,-int(6000,11500),"bills","ENERGY DIRECT DEBIT",{merchant:null});
    if(n===7)add(day+10*3600000,-3999,"bills","BROADBAND",{merchant:null});
    if(n===12)add(day+10*3600000,-1299,"entertainment","MUSIC SUBSCRIPTION");
    if(n===25&&key!=="2025-02"&&key!=="2025-03") {add(day+12*3600000,-45000,"custom_house","HOUSE SAVING",{merchant:null});add(day+13*3600000,-18000,"custom_investments","INVESTMENT CONTRIBUTION",{merchant:null});}
    if(n===15)add(day+9*3600000,-50000,"custom_doesnt_count","OWN ACCOUNT TRANSFER",{merchant:null});
    // Vary density and weekly pattern; one deliberately very quiet week.
    let count=key==="2024-02"&&n<=7?0:int(2,14)+(d.getUTCDay()===6?2:0);
    if(key==="2025-08") count+=4;
    for(let i=0;i<count;i++){
      const [cat,names,min,max]=pick(weighted), name=pick(names);
      const amount=-int(min,max);
      const t=day+int(6*3600,23*3600+3599)*1000;
      add(t,amount,cat,name);
      if(rand()<0.025)add(Math.min(t+int(1,5)*ms,end-1000),-amount,cat,name+" REFUND");
    }
    if(n===20&&m%3===0)add(day+15*3600000,int(1000,18000),"eating_out","SHARED DINNER CREDIT",{merchant:null});
    if(n===18&&m%4===0)add(day+13*3600000,int(80000,200000),"custom_emergency","SAVINGS WITHDRAWAL",{merchant:null});
  }
  history.sort((a,b)=>a.created.localeCompare(b.created)||a.id.localeCompare(b.id));
  const cases=[];
  const make=(name,rows,expected,options={})=>{
    const transactions=rows.map((r,i)=>tx(name+"_"+i,...r));
    cases.push({name,request:{account_id:"acc_fixture_"+name,limit:100},settings:{budget_start_day:1,ratios_bp:{LIVING:5000,FUN:2000,SAVING:3000},...options.settings},response:{transactions},expected,notes:options.notes??""});
  };
  const d=(day,time="12:00:00")=>"2026-06-"+String(day).padStart(2,"0")+"T"+time+"Z";
  make("net_normal",[[d(1),300000,"income","PAYROLL"],[d(2),-90000,"custom_rent","RENT"],[d(3),-8000,"eating_out","DINNER"],[d(4),4000,"eating_out","REIMBURSEMENT"],[d(5),-10000,"shopping","SHOP"],[d(6),10000,"shopping","REFUND"],[d(7),-60000,"custom_house","DEPOSIT"],[d(8),100000,"custom_house","WITHDRAWAL"],[d(9),-500000,"custom_doesnt_count","TRANSFER"],[d(10),-2000,"general","UNASSIGNED"]],{period:"2026-06",income:300000,actual:{LIVING:90000,FUN:4000,SAVING:-40000},targets:{LIVING:150000,FUN:60000,SAVING:90000},ignored:2});
  make("zero_income",[[d(2),-50000,"custom_rent","RENT"],[d(3),10000,"shopping","REFUND"]],{period:"2026-06",income:0,actual:{LIVING:50000,FUN:-10000,SAVING:0},targets:{LIVING:0,FUN:0,SAVING:0},progress:{LIVING:"∞%",FUN:"−∞%",SAVING:"—"}});
  make("extreme_runover",[[d(1),300000,"income","PAYROLL"],[d(2),-10000000,"shopping","EXTREME PURCHASE"],[d(3),-1,"groceries","ONE PENNY"]],{period:"2026-06",income:300000,actual:{LIVING:1,FUN:10000000,SAVING:0},fun_full_rows:166,fun_partial:2/3});
  make("income_category_wins",[[d(1),300000,"income","PAYROLL"],[d(2),10000,"income","REFUND LABELLED INCOME"],[d(3),-10000,"shopping","SHOP"],[d(4),600000,"custom_house","SAVING CREDIT"]],{period:"2026-06",income:310000,actual:{LIVING:0,FUN:10000,SAVING:-600000},targets:{LIVING:155000,FUN:62000,SAVING:93000}});
  make("negative_income",[[d(1),-50000,"income","PAYROLL REVERSAL"],[d(2),-1000,"groceries","GROCERY"]],{period:"2026-06",income:-50000,actual:{LIVING:1000,FUN:0,SAVING:0},targets:"OPEN_POLICY"},{notes:"Negative-income target policy still requires approval."});
  make("rounding",[[d(1),1,"income","ONE PENNY"],[d(2),-1,"groceries","ONE PENNY"]],{period:"2026-06",income:1,actual:{LIVING:1,FUN:0,SAVING:0},target_sum:1},{settings:{ratios_bp:{LIVING:3333,FUN:3333,SAVING:3334}}});
  make("cross_period_refund",[[ "2026-05-31T22:59:59Z",-12000,"shopping","PURCHASE"],["2026-05-31T23:00:00Z",12000,"shopping","REFUND"]],{period:"2026-06",income:0,actual:{LIVING:0,FUN:-12000,SAVING:0},may_fun:12000},{notes:"London BST local midnight at 23:00 UTC."});
  make("boundary_day_31",[["2024-02-28T23:59:59Z",-100,"groceries","BEFORE LEAP START"],["2024-02-29T00:00:00Z",-200,"groceries","ON LEAP START"],["2024-03-30T23:59:59Z",-300,"groceries","BEFORE NEXT START"],["2024-03-31T00:00:00Z",-400,"groceries","NEXT START"]],{period:"2024-02",income:0,actual:{LIVING:500,FUN:0,SAVING:0}},{settings:{budget_start_day:31},notes:"Period [29 Feb,31 Mar) local."});
  make("dst_repeated_hour",[["2026-10-25T00:30:00Z",-100,"transport","FIRST 01:30"],["2026-10-25T01:30:00Z",-200,"transport","SECOND 01:30"]],{period:"2026-10",income:0,actual:{LIVING:300,FUN:0,SAVING:0},local_day_total:300});
  make("sparse_and_unassigned",[[d(1),0,"shopping","ZERO AMOUNT"],[d(3),-400,null,"NO CATEGORY"],[d(4),-500,"custom_new","UNKNOWN NEW CATEGORY"],[d(5),-600,"mondo","TOPUP REVERSAL",{is_load:true,merchant:null}]],{period:"2026-06",income:0,actual:{LIVING:0,FUN:0,SAVING:0},ignored:3});
  make("merchant_shapes",[[d(1),-499,"eating_out","CAFÉ ÉTOILE",{merchant:{id:"merch_fixture_expanded",name:"Café Étoile",category:"eating_out"}}],[d(2),-500,"shopping","A".repeat(240),{merchant:null,notes:""}],[d(3),-1,"shopping","O’BRIEN & CO"]],{period:"2026-06",income:0,actual:{LIVING:0,FUN:1000,SAVING:0}});
  make("mixed_currency",[[d(1),10000,"income","GBP PAY"],[d(2),-1000,"shopping","GBP PURCHASE"],[d(3),-2000,"shopping","USD PURCHASE",{currency:"USD"}]],{period:"2026-06",income:10000,actual:{LIVING:0,FUN:1000,SAVING:0},separate_currency:{USD:{FUN:2000}}});
  make("standard_only",[[d(1),50000,"mondo","TOP UP",{is_load:true}],[d(2),-1200,"groceries","GROCERY"],[d(3),-450,"eating_out","COFFEE"],[d(4),-5000,"cash","ATM"]],{period:"2026-06",income:0,actual:{LIVING:1200,FUN:450,SAVING:0},ignored:2},{notes:"Documented standard category values only: no Income/custom fields. Do not infer income from top-up."});
  make("empty",[],{period:"2026-06",income:0,actual:{LIVING:0,FUN:0,SAVING:0}});
  const p=tx("pending","2026-12-04T10:00:00Z",-1200,"eating_out","PENDING CAFE",{settled:""});
  const corrected={...p,amount:-1450,category:"groceries",settled:"2026-12-05T11:00:00Z"};
  const burst=Array.from({length:205},(_,i)=>tx("page_"+String(i).padStart(3,"0"),"2026-12-03T12:00:00Z",-1,"groceries","SAME TIMESTAMP"));
  const sync={account:{accounts:[{id:"acc_fixture_personal",description:"Synthetic personal account",created:"2024-01-01T00:00:00Z",type:"uk_retail"}]},initial:{transactions:[p,...burst.slice(0,99)]},page_2:{transactions:burst.slice(98,198)},page_3:{transactions:burst.slice(197)},update:{transactions:[corrected,corrected]},empty_incremental:{transactions:[]},errors:[{status:401,body:{code:"unauthorized",message:"Synthetic expired authorisation"}},{status:429,body:{code:"rate_limited",message:"Synthetic rate limit"},headers:{"Retry-After":"2"}},{status:503,body:{code:"unavailable",message:"Synthetic service unavailable"}},{status:0,error:"offline"}],malformed:{transactions:[{...p,id:"tx_fixture_invalid_amount",amount:"12.00"},{...p,id:"tx_fixture_invalid_date",created:"not-a-date"},{...p,id:"tx_fixture_missing_category",category:undefined},{...p,id:"tx_fixture_declined",amount:-500,decline_reason:"INSUFFICIENT_FUNDS"}]},expected:{unique_after_pages:206,unique_after_update:206,corrected_id:p.id,corrected_amount:-1450,corrected_category:"groceries",duplicate_page_records:2,old_record_retained_after_empty:true,malformed_and_declined:"Quarantine invalid records; declined transaction handling is an open provider/financial policy, not a completed debit."}};
  const stress=Array.from({length:stressCount},(_,i)=>tx("stress_"+String(i).padStart(7,"0"),start+(i%1090)*ms+Math.floor(i/1090)*1000,-(i%10000+1),i%2?"groceries":"shopping","PERFORMANCE FIXTURE"));
  return {seed,as_of:"2026-12-05",timezone:"Europe/London",categories,mapping,history:{transactions:history},cases,sync,stress:{transactions:stress}};
}
if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
const out=resolve(process.argv[2] ?? 'fixtures/generated');
const seed=Number(process.argv[3] ?? 20261205);
const stressCount=Number(process.argv[4] ?? 100000);
if(!Number.isSafeInteger(seed)||!Number.isSafeInteger(stressCount)||stressCount<0||stressCount>1000000)throw new Error('Invalid seed or stress count (0..1000000)');
const data=generate(seed,stressCount);
mkdirSync(out,{recursive:true});
function save(name,value){writeFileSync(resolve(out,name),JSON.stringify(value,null,2)+'\n');}
save('history.json',data.history);save('edge-cases.json',data.cases);save('sync.json',data.sync);save('stress.json',data.stress);save('catalog.json',{seed:data.seed,as_of:data.as_of,timezone:data.timezone,categories:data.categories,mapping:data.mapping});
console.log(JSON.stringify({output:out,transactions:data.history.transactions.length,edgeCases:data.cases.length,stress:data.stress.transactions.length}));

}
