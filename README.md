# obs-automacao

Controle do **OBS Studio** pelo terminal e pelo **Claude Code**, com uma rotina de "registro do dia".

Na primeira sessão depois de ligar o computador, o Claude (ou o app [Domingo's](#domingos), o que abrir primeiro) pergunta:

> Olá Andrade, deseja registrar o dia no OBS?
>
> A) Sim, inicie a gravação de registros padrões. (gravação da tela inteira do computador.)
> B) Não.
> C) Sim, iremos fazer um registro com objetivos diferentes. (gravação da tela inteira mais áudio.)

A pergunta aparece **uma vez por boot**. Se o OBS já estiver gravando, ninguém pergunta.

## Comandos (`obsctl`)

| Comando | O que faz |
|---|---|
| `obsctl padrao` | grava a tela inteira, áudio mudo |
| `obsctl completo` | grava a tela inteira + áudio do desktop + microfone |
| `obsctl start` / `stop` | inicia / para com a configuração atual |
| `obsctl pause` / `resume` | pausa / retoma |
| `obsctl status` | `parado`, `gravando (hh:mm:ss)` ou `pausado` |
| `obsctl mute` / `unmute` | desliga / liga o áudio na gravação |

Se o OBS estiver fechado, o `obsctl` abre ele minimizado na bandeja. Só usa a biblioteca padrão do Python (fala o protocolo obs-websocket v5 direto) e lê a senha do WebSocket da própria configuração do OBS — nenhuma senha fica neste repositório.

## Como funciona a pergunta única

- `bin/obs-claude-hook` roda nos hooks `SessionStart` (qualquer abertura: nova, retomada ou limpa) e `UserPromptSubmit` (reforço, na primeira mensagem) do Claude Code. No primeiro uso do boot ele injeta no contexto do Claude o pedido para fazer a pergunta.
- A marca "já perguntei" é o arquivo `$XDG_RUNTIME_DIR/obs-claude-asked-<boot_id>`: some sozinha ao reiniciar.
- O Domingo's usa a mesma marca, então abrir os dois no mesmo dia pergunta só no primeiro.

## Instalar

Requisitos: Linux, OBS Studio (Flatpak `com.obsproject.Studio`), obs-websocket 5 (já vem no OBS 28+), Python 3.

```bash
./install.sh
```

Isso cria links em `~/.local/bin` para os scripts deste repositório, adiciona o hook em `~/.claude/settings.json` (sem apagar o que já existe) e liga o WebSocket do OBS (com o OBS fechado).

Configuração recomendada do OBS usada aqui: gravações em `~/Vídeos/Registros`, nome `Registro %CCYY-%MM-%DD %hh-%mm-%ss`, formato Hybrid MP4, encoder QuickSync (GPU Intel) em qualidade "HQ" (ICQ 16), saída 1920×1080 30 fps (resolução nativa, texto nítido). As entradas de áudio globais "Áudio do desktop" e "Mic/Aux" são mutadas/desmutadas pelo `obsctl` (nomes da interface em português).

## Domingo's

O app de terminal Domingo's traz a mesma rotina como um cartão na abertura (`a` / `b` / `c`) e os comandos `/gravar`, `/gravar-audio`, `/pausar`, `/retomar`, `/parar`, `/obs`. Ele chama o `obsctl` instalado por este repositório.
