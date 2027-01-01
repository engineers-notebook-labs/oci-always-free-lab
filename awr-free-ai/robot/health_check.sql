-- what the robot sees: run it yourself (as AWRBOT) after a load
set long 100000 pages 0 lines 200
select json_serialize(health_facts(1) pretty) from dual;
