# Prospecta

App de prospecção de negócios locais com OpenStreetMap/Overpass, pipeline, mensagens, criador de sites por categoria e registro de vendas com perfil responsável.

## Rodar localmente

1. Instale Node.js 18 ou superior.
2. Extraia a pasta `prospecta-app` para um local permanente.
3. Execute `Iniciar-Prospecta.ps1` ou rode `node server.js` nessa pasta.
4. Abra `http://localhost:3000`.
5. No primeiro acesso local, crie seu usuário e senha de administrador na tela inicial.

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

No modo local, prévias ficam em `dados.json` e os links ficam públicos para quem conhece o slug. No Vercel, a função pública procura apenas o slug pedido e devolve o HTML daquela página; as operações do painel exigem login. O Neon guarda os registros, com RLS da equipe autenticada; visitantes só leem a prévia ativa pelo slug.

## Vercel + Neon

O projeto está conectado ao repositório GitHub `caiionog/prospecta-local-app` e ao projeto Vercel `prospecta-local-app`. A integração Neon fornece `DATABASE_URL` e `DATABASE_URL_UNPOOLED` ao Vercel. O app usa Neon Managed Auth, Neon Data API e Postgres; as tabelas e políticas ficam em `neon/schema.sql`.

O esquema inicial foi aplicado ao branch `production` do banco Neon `neondb`. No primeiro acesso hospedado, informe seu e-mail e crie uma senha com pelo menos 8 caracteres. Essa primeira conta vinculada vira administradora. Depois, o admin adiciona as contas do time em **Configurações**. Não há senha inicial compartilhada nem senha padrão da nuvem.

O build do Vercel executa `npm run build` e gera `public/assets/neon-client.bundle.js`. As variáveis do banco são mantidas no Vercel, fora do navegador e do Git. Leads, pesquisas, prévias e vendas ficam no Postgres; cada venda referencia o perfil que a registrou.

Para configurar uma instalação nova, conecte o projeto Neon ao Vercel, habilite Neon Auth e Data API, aplique `neon/schema.sql` na branch de produção e faça o deploy. Em instalação local sem Neon, o app continua usando `dados.json` e o login local `admin` / `1234`.

## Publicar no GitHub e compartilhar com a equipe

O `.gitignore` exclui `dados.json` e segredos `.env`. Adicione colegas em **Settings → Collaborators** ou convide o time pela organização do GitHub.

## Origem

Servidor e primeira versão do gerador adaptados do `C:\Users\Caio\Downloads\prospecta.zip` enviado pelo usuário. O ZIP original já usava OpenStreetMap/Overpass sem chave Google.
