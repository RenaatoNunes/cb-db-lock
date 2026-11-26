component singleton {

    property name="dsn"   inject="coldbox:setting:dsn@cb-db-lock";
    property name="table" inject="coldbox:setting:table@cb-db-lock";

    public any function execute( required string jobName, required any target, numeric timeoutMinutes = 60 ) {
        if ( !acquire( arguments.jobName, arguments.timeoutMinutes ) ) {
            return;
        }

        try {
            return arguments.target();
        } finally {
            release( arguments.jobName );
        }
    }

    private boolean function acquire( required string jobName, required numeric timeoutMinutes ) {
        var res = "";
        
        // 1. Tenta atualizar um registro existente que esteja LIVRE ou EXPIRADO
        queryExecute(
            "UPDATE #table# 
             SET STATUS = 'OCUPADO', DATA_LOCK = CURRENT_TIMESTAMP
             WHERE JOB_NAME = :name 
               AND (STATUS = 'LIVRE' OR DATA_LOCK < (CURRENT_TIMESTAMP - INTERVAL '#arguments.timeoutMinutes#' MINUTE))",
            { name: { value: arguments.jobName, cfsqltype: "cf_sql_varchar" } },
            { datasource: dsn, result: "res" }
        );

        // Se atualizou, o lock é desse Pod. Pode executar o job.
        if ( res.recordcount > 0 ) {
            return true;
        }

        // 2. Se não atualizou, pode ser que o registro não exista. Tenta inserir.
        try {
            queryExecute(
                "INSERT INTO #table# (JOB_NAME, STATUS, DATA_LOCK) 
                 VALUES (:name, 'OCUPADO', CURRENT_TIMESTAMP)",
                { name: { value: arguments.jobName, cfsqltype: "cf_sql_varchar" } },
                { datasource: dsn, result: "resInsert" }
            );
            return true;
        } catch ( any e ) {
            // Se falhar o insert (Unique Constraint), é porque outro Pod inseriu 
            // entre o UPDATE e o INSERT. O lock não é deste Pod.
            return false;
        }
    }

    private void function release( required string jobName ) {
        queryExecute(
            "UPDATE #table# SET STATUS = 'LIVRE' WHERE JOB_NAME = :name",
            { name: { value: arguments.jobName, cfsqltype: "cf_sql_varchar" } },
            { datasource: dsn }
        );
    }
}