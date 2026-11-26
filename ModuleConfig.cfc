component {
    this.name         = "cb-db-lock";
    this.author       = "Renato Nunes";
    this.webUrl       = "";
    this.cfmapping    = "cb-db-lock";
    this.modelNamespace = "cb-db-lock";

    function configure() {
        // Configurações padrão que podem ser sobrescritas no Coldbox.cfc do projeto principal
        settings = {
            "dsn"   : "",             // Datasource (Obrigatório preencher no app)
            "table" : ""              // Nome da tabela (Obrigatório preencher no app)
        };
    }

    function onLoad() {
        if ( !len( settings.dsn ) ) {
            log.warn( "O módulo cb-db-lock foi carregado sem um DSN definido. O lock não funcionará." );
        }
    }
}