# 🌱 Prova de Impacto (Proof of Impact)

> Registro, validação e certificação de **ações de voluntariado** na blockchain.
> **HackWeb — RESTIC 29 · Desafio 3 (ImpactLedger) · Trilha Blockchain + Smart Contracts**

---

## 1. O problema

ONGs, empresas e projetos sociais têm dificuldade de **comprovar de forma confiável** as horas de voluntariado realizadas. Hoje isso depende de planilhas, declarações em papel e registros internos — informações fáceis de perder, alterar ou questionar, e difíceis de auditar. Para o voluntário, falta um comprovante reconhecido; para quem apoia (empresas, instituições), falta transparência sobre o impacto real.

## 2. A solução

A **Prova de Impacto** transforma cada ação de voluntariado em uma **evidência digital verificável**:

1. A plataforma autoriza **organizações** (ONGs/empresas) a registrarem ações.
2. Uma organização autorizada **registra (e valida)** a ação de um voluntário — categoria, horas, descrição e link da evidência. Tudo fica gravado **on-chain** e auditável.
3. As horas válidas são **acumuladas** por voluntário. Ao atingir a **meta** (padrão: 20h), o smart contract **emite automaticamente um certificado NFT (ERC-721)** para a carteira do voluntário.
4. **Qualquer pessoa** pode consultar o histórico e os certificados diretamente na blockchain — transparência e rastreabilidade reais.

## 3. Por que blockchain e smart contracts?

- **Histórico imutável e auditável**: cada registro é uma transação pública (eventos on-chain).
- **Automação confiável**: a emissão do certificado é feita pelo próprio contrato ao atingir a meta — sem intervenção manual, sem possibilidade de fraude.
- **Verificabilidade por terceiros**: empresas podem confirmar a participação de um voluntário sem depender da palavra de ninguém.

## 4. Arquitetura

| Camada | O que fica aqui |
|---|---|
| **On-chain** (Sepolia) | Histórico de ações, horas acumuladas, certificados NFT, eventos auditáveis |
| **Off-chain** | Arquivos de evidência (foto/PDF) referenciados por URL/IPFS |
| **Frontend (dApp)** | Página única (HTML + ethers.js) que conecta à MetaMask para registrar e consultar |

Fluxo: `Organização → registrarAcao() → evento AcaoRegistrada → meta atingida → mint NFT → evento CertificadoEmitido`

## 5. Tecnologias

- **Solidity** `^0.8.20`
- **OpenZeppelin** (ERC721URIStorage, Ownable)
- **Sepolia Testnet** (Ethereum)
- **MetaMask** + **ethers.js v6**
- **Remix IDE** (compilação e deploy)
- HTML/CSS/JavaScript (frontend)

## 6. Smart contract — principais funções

| Função | Descrição |
|---|---|
| `autorizarOrganizacao(address)` | Autoriza uma ONG/empresa (somente owner) |
| `registrarAcao(...)` | Registra e valida uma ação; emite certificado se a meta for atingida |
| `horasTotais(address)` | Horas validadas acumuladas de um voluntário |
| `certificadosEmitidos(address)` | Quantidade de certificados NFT do voluntário |
| `getAcoesPorVoluntario(address)` | Lista de ids das ações de um voluntário |
| `getAcao(id)` | Dados completos de uma ação |

## 7. Como executar

### Deploy do contrato (Remix)
1. Abra [remix.ethereum.org](https://remix.ethereum.org) e crie `ProvaDeImpacto.sol` com o conteúdo de `contracts/`.
2. Compile com a versão `0.8.20` ou superior.
3. Em **Deploy & Run**, selecione **Injected Provider - MetaMask** (com a **Sepolia** selecionada na carteira).
4. No campo do construtor, informe sua carteira como `admin` e clique em **Deploy**.
5. Copie o **endereço do contrato** gerado.

### Rodar o frontend
1. Em `frontend/index.html`, a constante `ENDERECO_CONTRATO` já está preenchida com o endereço do deploy (`0x8a8efd5b02f08138a772c5a01a391a2af1c8a4a9`).
2. Publique via **GitHub Pages** (Settings → Pages → branch `main` / pasta raiz ou `/frontend`) **ou** rode localmente com `npx serve frontend`.
3. Abra a página, conecte a MetaMask na Sepolia e use os painéis de **registrar** e **consultar**.

## 8. Demonstração funcional

Fluxo demonstrado: **registrar ação → validação on-chain → consulta do histórico → emissão automática do certificado NFT ao atingir a meta**.

- **Vídeo demo:** _(adicionar link do YouTube)_
- **Prints:** _(adicionar na pasta `/evidencias`)_

## 9. Demonstração auditável

- **Contrato na Sepolia:** `0x8a8efd5b02f08138a772c5a01a391a2af1c8a4a9`
- **Etherscan:** https://sepolia.etherscan.io/address/0x8a8efd5b02f08138a772c5a01a391a2af1c8a4a9
- **Transação de exemplo (registro):** _(adicionar link da tx)_
- **Transação de exemplo (emissão de certificado):** _(adicionar link da tx)_

## 10. Aplicação real

Pode ser adotada por ONGs para certificar voluntários, por empresas em programas de voluntariado corporativo (ESG) e por universidades para comprovar horas complementares — sempre com comprovação verificável por terceiros.

## 11. Uso de Inteligência Artificial (declaração obrigatória)

Em conformidade com a Política de Uso de IA do HackWeb, declaramos:

- **Ferramenta utilizada:** Claude (Anthropic), como **apoio** à escrita e revisão de código, documentação e materiais.
- A **autoria intelectual, as decisões de arquitetura e a supervisão** são da equipe, que compreende e é capaz de explicar todo o funcionamento do projeto.
- Não foram utilizados datasets externos.

## 12. Autoria

Projeto autoral e inédito, desenvolvido exclusivamente para o HackWeb (RESTIC 29) dentro do período do evento.

## Licença

MIT.
