component singleton {

	property name="dsn"   inject="coldbox:setting:dsn@cb-db-lock";
	property name="table" inject="coldbox:setting:table@cb-db-lock";

	public any function execute(
		required string jobName,
		required any target,
		numeric timeoutMinutes = 60
	){
		if ( !acquire( jobName = arguments.jobName, timeoutMinutes = arguments.timeoutMinutes ) ) {
			return false;
		}

		try {
			var result = arguments.target();
			return isNull( result ) ? true : result;
		} finally {
			releaseLock( jobName = arguments.jobName );
		}
	}

	private boolean function acquire( required string jobName, required numeric timeoutMinutes ){
		var local.res = "";

		queryExecute(
			"UPDATE #table# 
            SET STATUS = 'OCUPADO', DATA_LOCK = SYSDATE
            WHERE JOB_NAME = :name 
            AND (
                STATUS = 'LIVRE' 
                OR DATA_LOCK < (SYSDATE - (:timeout / 1440))
            )",
			{
				name    : { value : arguments.jobName, cfsqltype : "cf_sql_varchar" },
				timeout : {
					value     : arguments.timeoutMinutes,
					cfsqltype : "cf_sql_numeric"
				}
			},
			{ datasource : dsn, result : "local.res" }
		);

		if ( local.res.recordcount > 0 ) {
			return true;
		}

		var local.success = false;
		try {
			queryExecute(
				"INSERT INTO #table# (JOB_NAME, STATUS, DATA_LOCK) 
                VALUES (:name, 'OCUPADO', SYSDATE)",
				{ name : { value : arguments.jobName, cfsqltype : "cf_sql_varchar" } },
				{ datasource : dsn }
			);
			local.success = true;
		} catch ( any e ) {
			local.success = false;
		}

		return local.success;
	}

	private void function releaseLock( required string jobName ){
		queryExecute(
			"UPDATE #table# SET STATUS = 'LIVRE' WHERE JOB_NAME = :name",
			{ name : { value : arguments.jobName, cfsqltype : "cf_sql_varchar" } },
			{ datasource : dsn }
		);
	}

}