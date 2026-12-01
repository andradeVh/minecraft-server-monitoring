# Minecraft Server Monitoring

Infraestrutura de servidor Minecraft com Docker Compose, monitoramento de recursos utilizando Prometheus e Grafana, gerenciamento de acesso externo e backups automatizados.

O projeto foi desenvolvido como um laboratório prático de infraestrutura, com o objetivo de aplicar conceitos de conteinerização, monitoramento, automação e administração de serviços Linux.

## Arquitetura

A infraestrutura é composta por cinco serviços principais:

| Serviço | Responsabilidade |
|---|---|
| **Minecraft Server** | Servidor Minecraft Forge 1.20.1 |
| **Prometheus** | Coleta e armazenamento de métricas |
| **Node Exporter** | Exportação de métricas do sistema operacional |
| **Grafana** | Visualização e análise das métricas |
| **Playit** | Disponibilização do servidor para conexões externas |

### Fluxo de monitoramento

1. O Node Exporter coleta métricas de hardware e do sistema operacional.
2. O Prometheus consulta o Node Exporter em intervalos de 15 segundos.
3. O Grafana consulta o Prometheus para apresentar as métricas em dashboards.

O monitoramento contempla recursos do host, como CPU, memória, armazenamento e rede. Ele não representa métricas internas específicas do Minecraft.

## Tecnologias utilizadas

- **Linux:** ambiente de execução e administração da infraestrutura.
- **Docker:** conteinerização dos serviços.
- **Docker Compose:** orquestração e gerenciamento dos containers.
- **Prometheus:** coleta e armazenamento de métricas.
- **Grafana:** visualização de dados e dashboards.
- **Node Exporter:** exposição de métricas do host.
- **Bash:** automação de tarefas administrativas.
- **Cron:** agendamento de rotinas.
- **RCON:** gerenciamento remoto do servidor Minecraft.
- **DuckDNS:** atualização dinâmica de DNS utilizando IPv6.
- **Git:** controle de versão.

## Monitoramento

O Grafana apresenta informações sobre o estado e o consumo de recursos da máquina que hospeda a infraestrutura.

O dashboard incluído no projeto está disponível em:

`dashboards/dashboard_grafana.json`

Para utilizá-lo, importe o arquivo pela interface do Grafana e configure o Prometheus como fonte de dados.

**Acessos locais:**

| Serviço | Endereço |
|---|---|
| Grafana | http://localhost:3000 |
| Prometheus | http://localhost:9090 |
| Node Exporter | Porta interna 9100 |

O Grafana e o Prometheus estão vinculados ao endereço local da máquina, evitando exposição direta dessas interfaces à internet.

### Dashboard Grafana

![Dashboard Grafana](./dashboard_grafana.jpeg)

## Automação

### Backup do Minecraft

O projeto possui um script Bash para automatizar os backups dos dados persistentes do servidor.

` scripts/backup-minecraft.sh `

O processo realiza:

1. Solicitação de salvamento do mundo através do RCON (`save-all`).
2. Compactação dos dados do servidor em um arquivo `.tar.gz`.
3. Verificação da integridade do arquivo gerado.
4. Armazenamento do backup no diretório configurado.
5. Remoção de backups com mais de sete dias.

Execução manual:

```bash
./scripts/backup-minecraft.sh
```

O script também pode ser executado automaticamente pelo Cron.

### Atualização dinâmica de DNS

O script `scripts/update-duckdns.sh` identifica o endereço IPv6 global da interface de rede configurada e atualiza o registro correspondente no DuckDNS.

Execução manual:

```bash
./scripts/update-duckdns.sh
```

A rotina pode ser agendada pelo Cron para manter o endereço atualizado periodicamente.

### Agendamento com Cron

Exemplo de configuração:

```cron
*/5 * * * * /caminho/do/projeto/scripts/update-duckdns.sh >/dev/null 2>&1
0 4 * * * /caminho/do/projeto/scripts/backup-minecraft.sh >/dev/null 2>&1
```

Nesse exemplo, o DNS é atualizado a cada cinco minutos e o backup é executado diariamente às 4h.

Os horários seguem o fuso configurado no sistema operacional.

## Estrutura do projeto

```text
minecraft-server-monitoring/
├── dashboards/
│   └── dashboard_grafana.json
├── scripts/
│   ├── backup-minecraft.sh
│   └── update-duckdns.sh
├── .env.example
├── .gitignore
├── docker-compose.yml
├── prometheus.yml
└── README.md
```

Os dados persistentes dos serviços e os arquivos de backup são armazenados fora do repositório, conforme os caminhos definidos no arquivo `.env`.

## Instalação e configuração

### Requisitos

- Linux
- Docker Engine
- Docker Compose Plugin
- Git
- Conectividade com a internet
- Conta e chave de autenticação do Playit
- Conta e token do DuckDNS, caso utilize a atualização dinâmica de DNS

### 1. Clonar o repositório

```bash
git clone https://github.com/andradeVh/minecraft-server-monitoring.git

cd minecraft-server-monitoring
```

### 2. Configurar as variáveis de ambiente

Crie o arquivo `.env` a partir do modelo:

```bash
cp .env.example .env
```

Edite o arquivo:

```bash
nano .env
```

Configure os caminhos de armazenamento, credenciais do RCON e Grafana, chave do Playit e informações do DuckDNS.

O arquivo `.env` não deve ser versionado.

### 3. Iniciar a infraestrutura

```bash
docker compose up -d
```

Verifique o estado dos containers:

```bash
docker compose ps
```

Para acompanhar os logs:

```bash
docker compose logs -f
```

### 4. Configurar os scripts

Conceda permissão de execução:

```bash
chmod +x scripts/*.sh
```

Configure os agendamentos utilizando:

```bash
crontab -e
```

Adicione as tarefas com os caminhos absolutos do seu ambiente.

## Segurança

Algumas medidas adotadas no projeto:

- Credenciais armazenadas em variáveis de ambiente, fora do controle de versão.
- Interfaces do Grafana e Prometheus vinculadas ao localhost.
- Dados persistentes separados dos arquivos de configuração.

## Aprendizados e objetivos técnicos

Este projeto permitiu trabalhar com conceitos e ferramentas utilizados na administração de infraestrutura:

- Criação e gerenciamento de múltiplos containers com Docker Compose.
- Configuração de serviços e volumes persistentes.
- Coleta, consulta e visualização de métricas com Prometheus e Grafana.
- Diagnóstico de problemas de inicialização e comunicação entre serviços.
- Escrita de scripts Bash para automação administrativa.
- Gerenciamento de tarefas recorrentes com Cron.
- Configuração de DNS dinâmico utilizando IPv6.
- Implementação de rotinas de backup com verificação de integridade.
- Gerenciamento de credenciais e organização de configurações.

## Licença

Este projeto está licenciado sob a **GNU General Public License v3.0 (GPL-3.0)**.

Consulte o arquivo `LICENSE` do repositório para mais informações.

---

Desenvolvido como projeto prático de estudos em infraestrutura, Linux e DevOps.
