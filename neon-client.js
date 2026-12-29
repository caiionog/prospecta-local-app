import {createClient} from '@neon/neon-js/supabase';

let client;
function getClient(baseUrl){
  if(!client)client=createClient(baseUrl);
  return client;
}
window.prospectaNeon={
  configure:getClient,
  async signIn(baseUrl,email,password){return getClient(baseUrl).auth.signInWithPassword({email,password})},
  async signUp(baseUrl,email,password,name){return getClient(baseUrl).auth.signUp({email,password,options:{data:{name}}})},
  async refresh(baseUrl,refreshToken){return getClient(baseUrl).auth.refreshSession({refresh_token:refreshToken})},
  async signOut(baseUrl){if(client)await client.auth.signOut()},
  async changePassword(baseUrl,currentPassword,newPassword){const client=getClient(baseUrl);const {data,error}=await client.auth.updateUser({password:newPassword});return{data,error}}
};
