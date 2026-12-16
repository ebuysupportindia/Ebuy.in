const API = (window.EBUY_API_BASE || "").replace(/\/$/, "");
const supabaseReady = !!(window.supabase && window.EBUY_SUPABASE_URL && window.EBUY_SUPABASE_ANON_KEY &&
 !window.EBUY_SUPABASE_URL.includes("YOUR-PROJECT") && !window.EBUY_SUPABASE_ANON_KEY.includes("YOUR_"));
const supabase = supabaseReady ? window.supabase.createClient(window.EBUY_SUPABASE_URL, window.EBUY_SUPABASE_ANON_KEY) : null;
let products = [], cart = JSON.parse(localStorage.getItem("ebuy-cart") || "[]");
let token = localStorage.getItem("ebuy-token") || "";
const $ = id => document.getElementById(id);
const money = n => new Intl.NumberFormat("en-IN",{style:"currency",currency:"INR",maximumFractionDigits:0}).format(Number(n)||0);
function saveCart(){ $("cartCount").textContent=cart.reduce((s,x)=>s+x.qty,0); localStorage.setItem("ebuy-cart",JSON.stringify(cart)); }
function esc(s){return String(s??"").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));}
function say(id,t){$(id).textContent=t;}
async function api(path,opts={}) {
 if(!API || API.includes("YOUR-BACKEND-URL")) throw new Error("Backend URL abhi config.js mein set nahi hai.");
 const headers={"Content-Type":"application/json",...(opts.headers||{})}; if(token) headers.Authorization="Bearer "+token;
 const r=await fetch(API+path,{...opts,headers}); let d={}; try{d=await r.json()}catch{}
 if(!r.ok) throw new Error(d.error||`Server error ${r.status}`); return d;
}
function addCart(id){const p=products.find(x=>x._id===id);if(!p)return;const old=cart.find(x=>x.productId===id);if(old)old.qty=Math.min(10,old.qty+1);else cart.push({productId:id,qty:1});saveCart();say("cartMessage","Cart updated.");}
function render(items){
 $("resultCount").textContent=`${items.length} products`;
 $("products").innerHTML=items.length?items.map(p=>`<article class="product"><img src="${esc(p.image||"https://placehold.co/400x300?text=eBuy")}" alt="${esc(p.name)}"><div class="muted">${esc(p.category)}</div><h3>${esc(p.name)}</h3><div class="price">${money(p.price)}</div><div class="muted">${p.stock>0?`${p.stock} in stock`:"Out of stock"}</div><button ${p.stock<1?"disabled":""} data-add="${esc(p._id)}">Add to cart</button></article>`).join(""):"<p>No products listed yet.</p>";
 $("products").querySelectorAll("[data-add]").forEach(b=>b.onclick=()=>addCart(b.dataset.add));
}
async function load(){
 try{const d=await api("/products");products=Array.isArray(d)?d:[];render(products);
 const cats=[...new Set(products.map(p=>p.category).filter(Boolean))];
 $("categories").innerHTML=`<button data-cat="">All</button>`+cats.map(c=>`<button data-cat="${esc(c)}">${esc(c)}</button>`).join("");
 $("categories").querySelectorAll("button").forEach(b=>b.onclick=()=>render(products.filter(p=>!b.dataset.cat||p.category===b.dataset.cat)));
 }catch(e){$("products").innerHTML=`<p>${esc(e.message)}<br><small>Backend setup hone par products dikhne lagenge.</small></p>`;}
}
$("search").addEventListener("input",e=>render(products.filter(p=>(p.name||"").toLowerCase().includes(e.target.value.toLowerCase()))));
$("loginBtn").onclick=()=>{say("loginMessage","");$("loginDialog").showModal();};
$("sendOtp").onclick=async()=>{
 const email=$("email").value.trim().toLowerCase();
 if(!supabase){say("loginMessage","Supabase URL aur Publishable key config.js mein set karein.");return;}
 if(!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email)){say("loginMessage","Valid email address enter karein.");return;}
 try{
  const {error}=await supabase.auth.signInWithOtp({email,options:{shouldCreateUser:true}});
  if(error)throw error;
  say("loginMessage","Email par OTP bhej diya gaya. Inbox/Spam check karein.");
 }catch(e){say("loginMessage",e.message||"Email OTP send nahi hua. Supabase Auth settings check karein.");}
};
$("verifyOtp").onclick=async()=>{
 const email=$("email").value.trim().toLowerCase(), code=$("otp").value.trim(), name=$("customerName").value.trim();
 if(!name){say("loginMessage","Apna naam bharein.");return;}
 if(!/^\d{4,10}$/.test(code)){say("loginMessage","Email mein aaya OTP enter karein.");return;}
 try{
  const {data,error}=await supabase.auth.verifyOtp({email,token:code,type:"email"});if(error)throw error;
  const session=data.session;if(!session?.access_token)throw new Error("Supabase session nahi mili.");
  const result=await api("/auth/supabase-session",{method:"POST",body:JSON.stringify({access_token:session.access_token,name})});
  token=result.token;localStorage.setItem("ebuy-token",token);$("loginBtn").textContent="My account";
  say("loginMessage","Login successful. Welcome "+(result.user.name||"to eBuy")+"!");
 }catch(e){say("loginMessage",e.message||"OTP verification failed.");}
};
$("cartBtn").onclick=()=>{
 const rows=cart.map(c=>{const p=products.find(x=>x._id===c.productId);return p?{...p,qty:c.qty}:null}).filter(Boolean);
 $("cartItems").innerHTML=rows.map(p=>`<p>${esc(p.name)} × ${p.qty} — ${money(p.price*p.qty)}</p>`).join("")||"<p>Your cart is empty.</p>";
 $("cartTotal").textContent="Total: "+money(rows.reduce((s,p)=>s+p.price*p.qty,0));$("cartDialog").showModal();
};
$("year").textContent=new Date().getFullYear();saveCart();load();
