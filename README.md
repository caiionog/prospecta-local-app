# Prospecta

App de prospecção de negócios locais com OpenStreetMap/Overpass, pipeline, mensagens, criador de sites por categoria e registro de vendas com perfil responsável.

## Rodar localmente

1. Instale Node.js 18 ou superior.
2. Extraia a pasta `prospecta-app` para um local permanente.
3. Execute `Iniciar-Prospecta.ps1` ou rode `node server.js` nessa pasta.
4. Abra `http://localhost:3000`.
5. Primeiro acesso local: `admin` / `1234`. Troque a senha em **Configurações**.

Não precisa instalar pacotes npm. O app usa rede para consultar Nominatim e Overpass. Os registros locais ficam em `dados.json`; o arquivo é ignorado pelo Git. Faça cópia desse arquivo para preservar dados locais.

## Pesquisa

- Sugestões de cidades pelo Nominatim e estabelecimentos pelo Overpass/OpenStreetMap.
- Países da América do Sul, Europa e América do Norte.
- **Quente:** tem telefone e não foi identificado site próprio. **Morno:** sem telefone. **Frio:** tem site próprio e telefone.
- Redes sociais não contam como site próprio. O botão WhatsApp aparece quando o formato do número parece celular; essa inferência pode errar.
- Cada nova busca filtra a tabela pela cidade e segmento selecionados, para não misturar resultados de outras cidades. O painel **Pesquisas salvas** guarda cidade, país, segmento, quantidade, data e pessoa da equipe; **Buscar de novo** repete a consulta.
- Leads e pesquisas anteriores ficam armazenados. **Nova busca** limpa a cidade selecionada e mostra os leads guardados enquanto você prepara outra pesquisa.

OpenStreetMap é uma base comunitária e não lista todos os estabelecimentos. Os resultados estão limitados à resposta do Overpass (até 500 por consulta). A fonte é indicada no app. Consulte as [políticas do Nominatim](https://operations.osmfoundation.org/policies/nominatim/) e os termos do Overpass antes de uso intensivo. Atribuição e obrigações ODbL continuam aplicáveis.

## Sites gerados

Cada categoria tem paleta, chamada, lista inicial de serviços e ilustração vetorial própria incorporada no arquivo. Barbearia, salão, pet shop, academia, pilates, dentista, restaurante, oficina, padaria, imobiliária, veterinário e café têm temas próprios. A foto opcional enviada pelo usuário é incorporada ao HTML. O modelo de agendamento envia uma solicitação pelo WhatsApp, mas não bloqueia agenda nem confirma disponibilidade. Revise serviços e informações com o estabelecimento antes de publicar.

## Prévia hospedada

O botão **Gerar prévia** cria uma página permanente dentro deste app em `/p/<slug>`, com nome normalizado e um código aleatório. A página usa os dados salvos do estabelecimento, exibe aviso de demonstração e `noindex`; campos ausentes ficam identificados. Serviços e texto institucional só aparecem quando a equipe os informa. Prévia expira em 15 dias. **Renovar** inicia novo prazo; apagar é lógico, então o link passa a mostrar “Prévia indisponível”.

Depois de marcar como vendido, o painel libera **Exportar projeto**, que baixa ZIP estático com `index.html` e instruções de publicação no Cloudflare Pages. O ZIP não cria outro repositório nem deploy.

No modo local, prévias ficam em `dados.json` e os links ficam públicos para quem conhece o slug. No Vercel, a função pública procura apenas o slug pedido e devolve o HTML daquela página; as operações do painel exigem login. O Supabase guarda os registros em `site_previews`, com RLS restrita à equipe autenticada; o acesso anônimo ao banco fica bloqueado.

## Vercel + Supabase

O projeto inclui o handler serverless em `api/[...path].js`, configuração Vercel e o esquema Postgres em `supabase/schema.sql`.

1. Crie um projeto Supabase e execute `supabase/schema.sql` no SQL Editor. O esquema inclui a tabela de prévias `site_previews` e as regras RLS.
2. Crie a primeira conta em Supabase Auth com uma senha forte. Obtenha o UUID desse usuário e promova-o no SQL Editor: `update public.profiles set role='admin' where id='UUID_DA_CONTA';` O trigger do esquema cria o perfil no cadastro.
3. Importe este diretório como projeto na Vercel, usando `public` como diretório de saída (já definido em `vercel.json`).
4. Cadastre `SUPABASE_URL`, `SUPABASE_ANON_KEY` e `SUPABASE_SERVICE_ROLE_KEY` nas variáveis de ambiente do projeto Vercel. Use `.env.example` como referência. **Nunca exponha a service-role key no navegador nem a commite no Git.**
5. Faça o deploy. O login hospedado usa e-mail e senha de Supabase Auth. O administrador cria contas pela área **Configurações**. Leads e vendas ficam no Postgres; cada venda contém `profile_id`, uma FK para o perfil autenticado que a registrou.

O acesso local `admin` / `1234` é apenas para rodar no computador e não é usado na nuvem. A tabela `sales.profile_id` identifica o vendedor; a política RLS impede que um usuário atribua vendas ao perfil de outra pessoa. A chave de serviço fica somente no servidor Vercel.

## Publicar no GitHub e compartilhar com a equipe

O `.gitignore` exclui `dados.json` e segredos `.env`. Adicione colegas em **Settings → Collaborators** ou convide o time pela organização do GitHub.

## Origem

Servidor e primeira versão do gerador adaptados do `C:\Users\Caio\Downloads\prospecta.zip` enviado pelo usuário. O ZIP original já usava OpenStreetMap/Overpass sem chave Google.
