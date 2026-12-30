import {createClient} from '@neon/neon-js';

let client;
function getClient(baseUrl){
  if(!client)client=createClient(baseUrl);
  return client;
}
async function sessionResult(baseUrl){
  try{
    const result=await getClient(baseUrl).auth.getSession();
    if(result.error)return{data:null,error:result.error};
    const session=result.data?.session;
    return{data:{session:session?.token?{access_token:session.token,refresh_token:''}:null},error:null};
  }catch(error){return{data:null,error}}
}
window.prospectaNeon={
  configure:getClient,
  async signIn(baseUrl,email,password){
    try{const result=await getClient(baseUrl).auth.signIn.email({email,password});if(result.error)return{data:null,error:result.error};return sessionResult(baseUrl)}
    catch(error){return{data:null,error}}
  },
  async signUp(baseUrl,email,password,name){
    try{const result=await getClient(baseUrl).auth.signUp.email({email,password,name});if(result.error)return{data:null,error:result.error};return sessionResult(baseUrl)}
    catch(error){return{data:null,error}}
  },
  async refresh(baseUrl){return sessionResult(baseUrl)},
  async signOut(baseUrl){if(client)await client.auth.signOut()},
  async changePassword(baseUrl,currentPassword,newPassword){
    try{const result=await getClient(baseUrl).auth.changePassword({currentPassword,newPassword});return{data:result.data,error:result.error}}
    catch(error){return{data:null,error}}
  }
};
