// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title ProvaDeImpacto (Proof of Impact)
 * @author HackWeb RESTIC 29 - Desafio 3 (ImpactLedger)
 * @notice Plataforma on-chain para REGISTRAR, VALIDAR e CERTIFICAR acoes de
 *         impacto social (horas de voluntariado).
 *
 * COMO FUNCIONA (visao geral):
 *  1. O dono do contrato (plataforma) autoriza organizacoes (ONGs/empresas).
 *  2. Uma organizacao autorizada REGISTRA uma acao de impacto de um voluntario.
 *     O proprio registro feito por uma organizacao autorizada CONFERE a validacao
 *     (a organizacao atesta a acao). Tudo fica gravado on-chain e auditavel.
 *  3. As horas validas do voluntario sao somadas. Ao atingir cada META de horas,
 *     o contrato EMITE AUTOMATICAMENTE um certificado NFT (ERC-721) para o voluntario.
 *  4. Qualquer pessoa pode CONSULTAR o historico de acoes e os certificados,
 *     verificando tudo na blockchain (transparencia + rastreabilidade).
 *
 * On-chain  : historico de acoes, horas acumuladas, certificados NFT, eventos.
 * Off-chain : descricao detalhada e arquivos de evidencia (foto/PDF) via URI/IPFS.
 */
contract ProvaDeImpacto is ERC721URIStorage, Ownable {
    // -------------------------------------------------------------------------
    // Estruturas e estado
    // -------------------------------------------------------------------------

    /// @notice Representa uma acao de impacto registrada de forma auditavel.
    struct Acao {
        uint256 id;             // identificador sequencial da acao
        address voluntario;     // carteira do voluntario beneficiado
        address organizacao;    // organizacao que registrou (validou) a acao
        string categoria;       // ex: "Reciclagem", "Educacao", "Saude"
        string descricao;       // breve descricao da acao realizada
        uint256 horas;          // horas de voluntariado contabilizadas
        string evidenciaURI;    // link/IPFS da evidencia (foto, PDF, etc.) - off-chain
        uint256 dataRegistro;   // timestamp do registro on-chain
        bool validada;          // true: validada pela organizacao no registro
    }

    /// @notice Proximo id de NFT a ser emitido (certificados comecam em 1).
    uint256 private _proximoTokenId = 1;

    /// @notice Proximo id de acao de impacto (comeca em 1).
    uint256 public proximaAcaoId = 1;

    /// @notice Meta de horas para emissao de cada certificado. Padrao: 20h.
    uint256 public metaHoras = 20;

    /// @notice Organizacoes autorizadas a registrar/validar acoes.
    mapping(address => bool) public organizacaoAutorizada;

    /// @notice Dados de cada acao por id.
    mapping(uint256 => Acao) public acoes;

    /// @notice Lista de ids de acoes de cada voluntario (para auditoria).
    mapping(address => uint256[]) private acoesPorVoluntario;

    /// @notice Total de horas validadas acumuladas por voluntario.
    mapping(address => uint256) public horasTotais;

    /// @notice Quantidade de certificados (NFTs) ja emitidos por voluntario.
    mapping(address => uint256) public certificadosEmitidos;

    // -------------------------------------------------------------------------
    // Eventos (formam o historico auditavel; indexados para facil consulta)
    // -------------------------------------------------------------------------

    event OrganizacaoAutorizada(address indexed organizacao);
    event OrganizacaoRemovida(address indexed organizacao);
    event MetaHorasAtualizada(uint256 novaMeta);

    event AcaoRegistrada(
        uint256 indexed id,
        address indexed voluntario,
        address indexed organizacao,
        string categoria,
        uint256 horas,
        string evidenciaURI,
        uint256 dataRegistro
    );

    event CertificadoEmitido(
        uint256 indexed tokenId,
        address indexed voluntario,
        uint256 horasAcumuladas,
        string tokenURI
    );

    // -------------------------------------------------------------------------
    // Construtor
    // -------------------------------------------------------------------------

    /**
     * @param admin Carteira que sera dona da plataforma e ja fica autorizada
     *              a registrar acoes (util para a demonstracao).
     */
    constructor(address admin)
        ERC721("Certificado Prova de Impacto", "PDIMP")
        Ownable(admin)
    {
        organizacaoAutorizada[admin] = true;
        emit OrganizacaoAutorizada(admin);
    }

    // -------------------------------------------------------------------------
    // Controle de acesso
    // -------------------------------------------------------------------------

    modifier somenteOrganizacao() {
        require(organizacaoAutorizada[msg.sender], "Nao autorizado: somente organizacoes");
        _;
    }

    /// @notice Autoriza uma organizacao (ONG/empresa) a registrar acoes.
    function autorizarOrganizacao(address organizacao) external onlyOwner {
        require(organizacao != address(0), "Endereco invalido");
        organizacaoAutorizada[organizacao] = true;
        emit OrganizacaoAutorizada(organizacao);
    }

    /// @notice Remove a autorizacao de uma organizacao.
    function removerOrganizacao(address organizacao) external onlyOwner {
        organizacaoAutorizada[organizacao] = false;
        emit OrganizacaoRemovida(organizacao);
    }

    /// @notice Ajusta a meta de horas necessaria para cada certificado.
    function definirMetaHoras(uint256 novaMeta) external onlyOwner {
        require(novaMeta > 0, "Meta deve ser > 0");
        metaHoras = novaMeta;
        emit MetaHorasAtualizada(novaMeta);
    }

    // -------------------------------------------------------------------------
    // Registro e certificacao (logica principal)
    // -------------------------------------------------------------------------

    /**
     * @notice Registra (e valida) uma acao de impacto de um voluntario.
     *         Se a meta de horas for atingida, emite automaticamente o(s)
     *         certificado(s) NFT correspondente(s).
     * @param voluntario     Carteira do voluntario.
     * @param categoria      Categoria da acao (ex: "Reciclagem").
     * @param descricao      Descricao curta da acao.
     * @param horas          Horas contabilizadas (> 0).
     * @param evidenciaURI   Link/IPFS da evidencia off-chain.
     * @param certificadoURI Metadata (URI) usada caso um certificado seja emitido.
     */
    function registrarAcao(
        address voluntario,
        string calldata categoria,
        string calldata descricao,
        uint256 horas,
        string calldata evidenciaURI,
        string calldata certificadoURI
    ) external somenteOrganizacao {
        require(voluntario != address(0), "Voluntario invalido");
        require(horas > 0, "Horas devem ser > 0");

        uint256 id = proximaAcaoId++;

        acoes[id] = Acao({
            id: id,
            voluntario: voluntario,
            organizacao: msg.sender,
            categoria: categoria,
            descricao: descricao,
            horas: horas,
            evidenciaURI: evidenciaURI,
            dataRegistro: block.timestamp,
            validada: true
        });

        acoesPorVoluntario[voluntario].push(id);
        horasTotais[voluntario] += horas;

        emit AcaoRegistrada(
            id,
            voluntario,
            msg.sender,
            categoria,
            horas,
            evidenciaURI,
            block.timestamp
        );

        // Automacao: emite certificados pendentes conforme a meta de horas.
        _verificarEEmitirCertificados(voluntario, certificadoURI);
    }

    /**
     * @dev Emite quantos certificados forem devidos (caso o voluntario tenha
     *      cruzado uma ou mais metas de horas desde o ultimo registro).
     */
    function _verificarEEmitirCertificados(
        address voluntario,
        string calldata certificadoURI
    ) internal {
        uint256 certificadosDevidos = horasTotais[voluntario] / metaHoras;

        while (certificadosEmitidos[voluntario] < certificadosDevidos) {
            certificadosEmitidos[voluntario] += 1;

            uint256 tokenId = _proximoTokenId++;
            _safeMint(voluntario, tokenId);
            _setTokenURI(tokenId, certificadoURI);

            emit CertificadoEmitido(
                tokenId,
                voluntario,
                horasTotais[voluntario],
                certificadoURI
            );
        }
    }

    // -------------------------------------------------------------------------
    // Consultas (view) - leitura publica e auditavel
    // -------------------------------------------------------------------------

    /// @notice Retorna os dados completos de uma acao pelo id.
    function getAcao(uint256 id) external view returns (Acao memory) {
        require(id > 0 && id < proximaAcaoId, "Acao inexistente");
        return acoes[id];
    }

    /// @notice Retorna os ids de todas as acoes de um voluntario.
    function getAcoesPorVoluntario(address voluntario)
        external
        view
        returns (uint256[] memory)
    {
        return acoesPorVoluntario[voluntario];
    }

    /// @notice Quantidade de acoes do voluntario.
    function quantidadeAcoes(address voluntario) external view returns (uint256) {
        return acoesPorVoluntario[voluntario].length;
    }

    /// @notice Total de acoes registradas na plataforma.
    function totalAcoes() external view returns (uint256) {
        return proximaAcaoId - 1;
    }

    /// @notice Total de certificados (NFTs) ja emitidos na plataforma.
    function totalCertificados() external view returns (uint256) {
        return _proximoTokenId - 1;
    }
}
