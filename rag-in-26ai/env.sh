# source this once per login:  . env.sh
export ORACLE_HOME=/opt/oracle/product/26ai/dbhomeFree
export PATH=$ORACLE_HOME/bin:$PATH
alias sysdba='sudo -u oracle env ORACLE_HOME=$ORACLE_HOME ORACLE_SID=FREE $ORACLE_HOME/bin/sqlplus / as sysdba'
# let the oracle user read the lab scripts (your home stays unlistable, *.pw files stay private)
chmod 711 ~ ; chmod 755 ~/rag-lab ; chmod -R a+rX ~/rag-lab
