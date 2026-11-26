# cb-db-lock

Módulo ColdBox para controle de execução distribuída (Distributed Locking) via Banco de Dados.

## Instalação

```bash
box install git+https://github.com/RenaatoNunes/cb-db-lock.git
```

## Configuração

Adicione as configurações do módulo:

```javascript
moduleSettings = {
    'cb-db-lock': {
        dsn: 'seu_datasource_aqui',
        table: 'STG_JOB_LOCK'
    }
};
```

## Uso

Injete o serviço de lock e use `execute()` para garantir que a lógica do job seja executada por apenas um pod por vez:

```cfml
property name='lock' inject='LockService@cb-db-lock';

public void function meuJobAgendado() {
    lock.execute(
        jobName = 'NOME_UNICO_DO_JOB',
        target = function() {
            // Sua lógica que deve rodar em apenas um pod por vez aqui
            writeLog('Processando carga de dados...');
        }
    );
}
```

## Criação da tabela no Oracle

Execute este script para criar a tabela necessária:

```sql
CREATE TABLE STG_JOB_LOCK (
    JOB_NAME   VARCHAR2(100) NOT NULL,
    STATUS     VARCHAR2(20)  NOT NULL,
    DATA_LOCK  TIMESTAMP     DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT PK_STG_JOB_LOCK PRIMARY KEY (JOB_NAME)
);
```
