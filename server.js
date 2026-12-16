import "dotenv/config";
import express from "express";
import cors from "cors";
import path from "path";
import { fileURLToPath } from "url";
import crypto from "crypto";
import Razorpay from "razorpay";
import { createClient } from "@supabase/supabase-js";

const app=express();
const __dirname=path.dirname(fileURLToPath(import.meta.url));
const required=["SUPABASE_URL","SUPABASE_ANON_KEY","SUPABASE_SERVICE_ROLE_KEY"];
for(const k of required) if(!process.env[k]) console.warn(`Missing ${k} in .env`);
const adminDb=createClient(process.env.SUPABASE_URL||"",process.env.SUPABASE_SERVICE_ROLE_KEY||"");
const authDb=createClient(process.env.SUPABASE_URL||"",process.env.SUPABASE_ANON_KEY||"");
const razorpay=process.env.RAZORPAY_KEY_ID&&process.env.RAZORPAY_KEY_SECRET
 ? new Razorpay({key_id:process.env.RAZORPAY_KEY_ID,key_secret:process.env.RAZORPAY_KEY_SECRET})
 : null;

app.use(cors({origin:process.env.APP_ORIGIN||true}));
app.use(express.json({limit:"1mb"}));
app.use(express.static(path.join(__dirname,"public")));

async function userFrom(req){
 const h=req.headers.authorization||"";
 if(!h.startsWith("Bearer ")) return null;
 const {data,error}=await authDb.auth.getUser(h.slice(7));
 return error?null:data.user;
}
async function requireUser(req,res,next){
 const user=await userFrom(req);
 if(!user) return res.status(401).json({error:"Please login first"});
 req.user=user; next();
}
async function requireAdmin(req,res,next){
 const {data,error}=await adminDb.from("profiles").select("role").eq("id",req.user.id).single();
 if(error||data?.role!=="admin") return res.status(403).json({error:"Admin access required"});
 next();
}
const fail=(res,error,status=400)=>res.status(status).json({error:error?.message||String(error)});

app.get("/api/health",(_,res)=>res.json({ok:true,app:"eBuy API"}));
app.get("/api/products",async(req,res)=>{
 let q=adminDb.from("products").select("id,name,description,category,price,mrp,stock,image_url,store_id").eq("status","active").gt("stock",0).order("created_at",{ascending:false});
 if(req.query.q) q=q.ilike("name",`%${String(req.query.q).slice(0,60)}%`);
 if(req.query.category) q=q.eq("category",String(req.query.category).slice(0,60));
 const {data,error}=await q.limit(100);
 if(error)return fail(res,error,500); res.json({products:data||[]});
});
app.get("/api/me",requireUser,async(req,res)=>{
 const {data,error}=await adminDb.from("profiles").select("id,full_name,phone,role").eq("id",req.user.id).single();
 if(error)return fail(res,error,500); res.json({user:req.user,profile:data});
});
app.post("/api/seller/store",requireUser,async(req,res)=>{
 const name=String(req.body.store_name||"").trim();
 if(name.length<2||name.length>80)return fail(res,"Store name must be 2–80 characters");
 const {data,error}=await adminDb.from("stores").insert({owner_id:req.user.id,store_name:name,description:String(req.body.description||"").slice(0,500),status:"pending"}).select().single();
 if(error)return fail(res,error); res.status(201).json({store:data});
});
app.post("/api/seller/products",requireUser,async(req,res)=>{
 const {data:store,error:se}=await adminDb.from("stores").select("id,status").eq("owner_id",req.user.id).eq("status","approved").single();
 if(se||!store)return fail(res,"An approved seller store is required",403);
 const name=String(req.body.name||"").trim(), price=Number(req.body.price), stock=Number(req.body.stock);
 if(name.length<2||!Number.isFinite(price)||price<0||!Number.isInteger(stock)||stock<0)return fail(res,"Invalid product name, price or stock");
 const {data,error}=await adminDb.from("products").insert({store_id:store.id,name,description:String(req.body.description||"").slice(0,2000),category:String(req.body.category||"Other").slice(0,60),price,mrp:req.body.mrp?Number(req.body.mrp):null,stock,image_url:req.body.image_url||null,status:"pending"}).select().single();
 if(error)return fail(res,error); res.status(201).json({product:data,message:"Product submitted for admin approval"});
});
app.get("/api/seller/orders",requireUser,async(req,res)=>{
 const {data:stores,error:se}=await adminDb.from("stores").select("id").eq("owner_id",req.user.id);
 if(se)return fail(res,se,500);
 const ids=(stores||[]).map(x=>x.id); if(!ids.length)return res.json({items:[]});
 const {data,error}=await adminDb.from("order_items").select("*,orders(id,order_status,payment_status,created_at,customer_id)").in("seller_store_id",ids).order("id",{ascending:false});
 if(error)return fail(res,error,500); res.json({items:data||[]});
});
app.get("/api/admin/overview",requireUser,requireAdmin,async(req,res)=>{
 const names=["profiles","stores","products","orders"];
 const counts={};
 for(const t of names){const {count,error}=await adminDb.from(t).select("*",{count:"exact",head:true});if(error)return fail(res,error,500);counts[t]=count;}
 res.json({counts});
});
app.get("/api/admin/pending",requireUser,requireAdmin,async(req,res)=>{
 const [s,p]=await Promise.all([
  adminDb.from("stores").select("*").eq("status","pending"),
  adminDb.from("products").select("*").eq("status","pending")
 ]);
 if(s.error)return fail(res,s.error,500);if(p.error)return fail(res,p.error,500);
 res.json({stores:s.data,products:p.data});
});
app.post("/api/admin/approve",requireUser,requireAdmin,async(req,res)=>{
 const {type,id,status}=req.body;
 if(!["stores","products"].includes(type)||!["approved","active","rejected","inactive"].includes(status)||!id)return fail(res,"Invalid approval request");
 const field=type==="stores"?"status":"status";
 const allowed=type==="stores"?["approved","rejected","blocked"]:["active","rejected","inactive"];
 if(!allowed.includes(status))return fail(res,"Invalid status for this item");
 const {data,error}=await adminDb.from(type).update({[field]:status}).eq("id",id).select().single();
 if(error)return fail(res,error);res.json({item:data});
});
app.post("/api/payments/create-order",requireUser,async(req,res)=>{
 if(!razorpay)return fail(res,"Payment gateway is not configured",503);
 const items=Array.isArray(req.body.items)?req.body.items:[];
 if(!items.length||items.length>30)return fail(res,"Cart is empty or too large");
 const ids=[...new Set(items.map(x=>String(x.id)))];
 const {data:products,error}=await adminDb.from("products").select("id,name,price,stock,store_id,status").in("id",ids);
 if(error)return fail(res,error,500);
 if(products.length!==ids.length)return fail(res,"One or more products are unavailable");
 let total=0,lines=[];
 for(const item of items){
  const p=products.find(x=>x.id===String(item.id)),qty=Number(item.quantity);
  if(!p||p.status!=="active"||!Number.isInteger(qty)||qty<1||qty>p.stock)return fail(res,"Invalid product or quantity");
  total+=Number(p.price)*qty;lines.push({product_id:p.id,seller_store_id:p.store_id,quantity:qty,unit_price:p.price});
 }
 if(total<=0||total>1000000)return fail(res,"Invalid order total");
 const address=req.body.address;
 if(!address||typeof address!=="object"||!address.name||!address.phone||!address.line1||!address.pincode)return fail(res,"Complete delivery address required");
 const order=await razorpay.orders.create({amount:Math.round(total*100),currency:"INR",receipt:`ebuy_${Date.now()}`});
 const {data:dbOrder,error:oe}=await adminDb.from("orders").insert({customer_id:req.user.id,total,payment_status:"pending",order_status:"placed",address}).select().single();
 if(oe)return fail(res,oe,500);
 const {error:ie}=await adminDb.from("order_items").insert(lines.map(x=>({...x,order_id:dbOrder.id})));
 if(ie){await adminDb.from("orders").delete().eq("id",dbOrder.id);return fail(res,ie,500);}
 const {error:pe}=await adminDb.from("payments").insert({order_id:dbOrder.id,provider_order_id:order.id,amount:total,status:"created"});
 if(pe)return fail(res,pe,500);
 res.json({orderId:dbOrder.id,razorpayOrderId:order.id,amount:order.amount,currency:"INR",keyId:process.env.RAZORPAY_KEY_ID});
});
app.post("/api/payments/verify",requireUser,async(req,res)=>{
 const {razorpay_order_id,razorpay_payment_id,razorpay_signature,order_id}=req.body;
 if(!razorpay||!razorpay_order_id||!razorpay_payment_id||!razorpay_signature||!order_id)return fail(res,"Missing payment details");
 const expected=crypto.createHmac("sha256",process.env.RAZORPAY_KEY_SECRET).update(`${razorpay_order_id}|${razorpay_payment_id}`).digest("hex");
 const a=Buffer.from(expected),b=Buffer.from(razorpay_signature);
 if(a.length!==b.length||!crypto.timingSafeEqual(a,b))return fail(res,"Payment signature verification failed",400);
 const {data:order,error:oe}=await adminDb.from("orders").select("id,customer_id,payment_status").eq("id",order_id).single();
 if(oe||order.customer_id!==req.user.id)return fail(res,"Order not found",404);
 const {data:payment,error:pe}=await adminDb.from("payments").select("id,provider_order_id").eq("order_id",order_id).single();
 if(pe||payment.provider_order_id!==razorpay_order_id)return fail(res,"Payment order mismatch");
 const {error:ue}=await adminDb.from("payments").update({provider_payment_id:razorpay_payment_id,status:"paid"}).eq("id",payment.id);
 if(ue)return fail(res,ue,500);
 const {error:oe2}=await adminDb.from("orders").update({payment_status:"paid",order_status:"confirmed"}).eq("id",order_id);
 if(oe2)return fail(res,oe2,500);
 res.json({verified:true,message:"Payment verified",orderId:order_id});
});
app.get("/api/orders",requireUser,async(req,res)=>{
 const {data,error}=await adminDb.from("orders").select("*,order_items(*)").eq("customer_id",req.user.id).order("created_at",{ascending:false});
 if(error)return fail(res,error,500);res.json({orders:data||[]});
});
app.get("*",(req,res)=>res.sendFile(path.join(__dirname,"public","index.html")));
const port=process.env.PORT||3000;
app.listen(port,()=>console.log(`eBuy running on port ${port}`));
