# GEM Dados - Voluntariado (Site)

Bem-vindo ao repositório do site **GEM Dados - Voluntariado**. Este repositório contém o código-fonte da landing page e recursos integrados associados ao programa de mentoria e voluntariado em dados da GEM.

## 🛠️ Stack Tecnológica

O projeto foi construído focando em desenvolvimento ágil, baixo custo de manutenção e acesso rápido, adotando tecnologias web essenciais sem super-engenharia:
- **Front-end / UI**: HTML5 Semântico, CSS3 (Vanilla), JavaScript (Vanilla).
- **Servidor Web / Container**: Nginx (Alpine Linux) empacotado e configurado via Docker (porta `80`).
- **Infraestrutura em Nuvem (GCP)**:
  - **Google Artifact Registry**: Repositório de imagens Docker configurado (`gem-repo`).
  - **Google Cloud Build**: Serviço para construção contínua das imagens Docker.
  - **Google Cloud Run**: Serviço serverless para hospedagem de containers. A aplicação está configurada para escalar a 0, minimizando custos.

---

## 💻 Como Executar/Desenvolver Localmente

Como não há passo de compilação (build) pesado (como Webpack/Vite para frameworks como React ou Vue), você pode rodar e aplicar manutenções em tempo real muito facilmente.

### Opção 1: Servidor Local (Recomendado para Edição Rápida)
Se você usa VS Code, a melhor forma é via **Live Server**.
1. Abra o diretório do projeto no VS Code.
2. Abra o arquivo base, como `index.html` ou `voluntario.html`.
3. Clique no botão "Go Live" no canto inferior direito do VS Code.
4. O site abrirá em seu navegador padrão em `http://127.0.0.1:5500`.
   - *Suas edições de CSS/JS/HTML darão refresh automático na página.*

*Alternativamente, usando Python (se já instalado):*
```bash
python -m http.server 8000
```
E acesse `http://localhost:8000`.

### Opção 2: Teste de Imagem (Recomendado antes de Deploys e Validação do Nginx)
Para ter o ambiente mais fiel ao de produção e testar o roteamento do Web Server Nginx e a diretriz estática `Dockerfile`, execute o Docker na sua máquina:
```bash
# 1. Construir a imagem Docker localmente
docker build -t gem-voluntariado-local .

# 2. Rodar o container mapeando a porta 8080 para a 80 interna
docker run -p 8080:80 gem-voluntariado-local
```
O site estará disponível no browser em `http://localhost:8080`.

---

## ☁️ Deploy e Nuvem

O site roda de forma otimizada (*Cost Optimization*) num container gerido pelo Google Cloud Run. Siga as orientações para o deploy:

### Pré-requisitos (Configuração Inicial da Infraestrutura)
Se é a primeira vez rodando o projeto numa nova conta do GCP ou nova máquina de dev:
1. Ter o [Google Cloud SDK (gcloud CLI)](https://cloud.google.com/sdk/docs/install) instalado e devidamente logado:
   ```bash
   gcloud auth login
   ```
2. Garantir que você tem acesso e está apontando para o projeto correto, `gem-dados`:
   ```bash
   gcloud config set project gem-dados
   ```
3. Executar o script auxiliar de ambiente Windows `setup_pro_tips.ps1`.
   - Isso habilita a API do Artifact Registry, cria o repósitorio Docker `gem-repo` no GCP US-Central1 e escreve o descritor de manutenção (`cleanup-policy.json`) que ajuda a não acumular imagens caras no Artifact Registry.

### Rotina de Deploy (Como atualizar Produção)
Para subir novidades, melhorias de UI, etc. (após aprovar/testar localmente), foram criados scripts automatizados. Escolha o seu de acordo com seu SO:

**No Windows (PowerShell):**
```powershell
.\deploy_to_cloud_run.ps1
```

**No Linux / macOS (Bash):**
```bash
./deploy.sh
```

**O que o script faz em background?**
1. Chama o `gcloud builds submit` usando a imagem no formato `us-central1-docker.pkg.dev/...` e envia o código para análise de build no GCP.
2. Faz o push automático para o repósitório do Artifact Registry da conta.
3. Se a tag/build tiver sucesso, executa o comando `gcloud run deploy [SERVICE_NAME]` (onde SERVICE_NAME = `gem-voluntariado`).
4. Configura as regras em `gem-voluntariado` automaticamente permitindo acessos não-autenticados, alocando 1 vCPU e 256MiB de memória (suficiente para o Nginx e o conteúdo estático atual).

---

## 🔧 Manutenção e Arquitetura do Site

- **Estilos (CSS)**: As classes, variáveis de cores (root theme), grid, responsividade (media queries) e design mode (dark/light) estão alocados de modo central em `style.css`. Evite Tailwind/Bootstrap em um primeiro momento por compatibilidade à decisão inicial de design de adotar CSS Vanilla.
- **Scripts (JS)**: O arquivo `script.js` escuta os eventos do DOM, principalmente para transições de UI e ações de botão em tela.
- **Rotas e Páginas**: A navegação é pura e multipage via `<a href="...">`.
  - Página Base/Home: `index.html`
  - Área da Mentoria/Voluntário: `voluntario.html`
  - Para novas áreas basta criar o `arquivo.html` na raiz e adicionar os links no header em `index.html` e demais documentos.
- **Testes**: No pipeline atual, o foco é ser leve e simples. Eventualmente, para escalar o desenvolvimento ou implementar lógica complexa JavaScript em Client Side, recomenda-se adotar o [**Vitest**](https://vitest.dev/) (pois _o modelo/time tem preferência pela suíte de teste do ecossistema Vite_).
- **Políticas de Cleanup**: Uma das otimizações para equipe GCP está no auto-cleanup das versões de container listadas no `cleanup-policy.json`. Apenas atente-se de rodar/aplicá-la nos buckets/repos caso haja muito refugo de Artifacts e isso onere o faturamento da conta `gem-dados`.

## 👥 Contatos da Equipe
Para acionar infraestrutura, discutir arquitetura e suporte técnico:
- **Email/Engenharia & Apoio**: `hub@gem.ong.br`
