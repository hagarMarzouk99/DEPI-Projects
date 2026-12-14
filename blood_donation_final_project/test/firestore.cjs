// Run against the local Firestore emulator only.
const {initializeTestEnvironment,assertFails,assertSucceeds}=require('@firebase/rules-unit-testing');
const {doc,collection,getDocs,query,where,getDoc,setDoc,updateDoc,deleteDoc,serverTimestamp,setLogLevel}=require('firebase/firestore');
setLogLevel('silent');
async function main(){
 const env=await initializeTestEnvironment({projectId:'demo-lifedrop',firestore:{host:'127.0.0.1',port:8787,rules:require('fs').readFileSync('firestore.rules','utf8')}});
 try{
 await env.clearFirestore();
 const [a,b,c]=['a','b','c'].map(uid=>env.authenticatedContext(uid).firestore());
 const guest=env.unauthenticatedContext().firestore();
 const yes=assertSucceeds,no=assertFails;
 await yes(setDoc(doc(a,'users/a'),{name:'A'}));
 await no(getDoc(doc(b,'users/a')));
 await yes(setDoc(doc(a,'donors/a'),{userId:'a',isAvailable:true}));
 await yes(getDoc(doc(b,'donors/a')));
 await no(getDoc(doc(guest,'donors/a')));
 const r=doc(a,'requests/1');
 await yes(setDoc(r,{userId:'a',createdAt:serverTimestamp(),status:'Active',responsesCount:0}));
 await yes(getDocs(query(collection(a,'requests'),where('userId','==','a'))));
 await no(getDoc(doc(b,'requests/1')));
 await no(updateDoc(r,{userId:'b'}));
 await yes(updateDoc(r,{status:'Completed'}));
 await no(deleteDoc(doc(b,'requests/1')));
 await yes(deleteDoc(r));
 await env.withSecurityRulesDisabled(ctx=>setDoc(doc(ctx.firestore(),'notifications/1'),{userId:'a',isRead:false}));
 await yes(getDocs(query(collection(a,'notifications'),where('userId','==','a'))));
 await no(getDoc(doc(b,'notifications/1')));
 await yes(updateDoc(doc(a,'notifications/1'),{isRead:true}));
 await no(updateDoc(doc(a,'notifications/1'),{title:'new'}));
 const chat=doc(a,'conversations/a_b');
 await yes(getDoc(chat));
 await yes(setDoc(chat,{participants:['a','b']}));
 await yes(getDocs(query(collection(b,'conversations'),where('participants','array-contains','b'))));
 await no(updateDoc(chat,{participants:['a','c']}));
 const msg='conversations/a_b/messages/1';
 await yes(setDoc(doc(a,msg),{senderId:'a',text:'Hello',sentAt:serverTimestamp()}));
 await yes(getDoc(doc(b,msg)));
 await no(getDoc(doc(c,msg)));
 console.log('23 Firestore assertions passed');
 }finally{await env.cleanup();}
}
main().catch(e=>{console.error(e);process.exitCode=1});
