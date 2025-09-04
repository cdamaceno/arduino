# Instalador Automatizado da Arduino IDE para Linux Mint

Este repositório contém um script de shell (`.sh`) para automatizar completamente a instalação da **Arduino IDE v1.8.19** em sistemas baseados em Debian, com foco no Linux Mint.

O objetivo é criar uma instalação robusta e pronta para uso em ambientes com múltiplos usuários, como laboratórios de informática e escolas.

## Recursos Principais

- **Instalação Automatizada:** Instala a IDE e configura todas as permissões necessárias.
- **Multi-Usuário:** Funciona para todos os usuários, incluindo a **Sessão Convidado (Guest)**.
- **Permissões USB Automáticas:** Resolve o erro de "Permissão Negada" de forma definitiva.
- **Atalhos:** Cria atalhos no menu de aplicativos e na Área de Trabalho.

## Como Instalar

Para fazer a instalação completa, copie a linha de comando abaixo, cole no seu terminal e pressione Enter. O processo pedirá sua senha de administrador para continuar.

```bash
wget [https://raw.githubusercontent.com/cdamaceno/arduino/main/arduino.sh](https://raw.githubusercontent.com/cdamaceno/arduino/main/arduino.sh) && chmod +x arduino.sh && sudo ./arduino.sh
