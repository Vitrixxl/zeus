create table t(a integer primary key,b text,c real);
with recursive n(i) as (select 1 union all select i+1 from n where i<5000) insert into t select i, 'x'||(i*7919%1009), i*0.5 from n;
create index ib on t(b); select count(*),sum(a),avg(c) from t; select b,count(*) from t group by b order by 2 desc,1 limit 5;
select a.a,b.b from t a join t b on a.a=b.a+1 where a.b like 'x1%' order by a.c desc limit 4; update t set c=c*2 where a%3=0; delete from t where a%7=0; select sum(c),count(*) from t; pragma integrity_check;
select printf('%08.3f|%x|%s',3.14159,255,'q'), 1, substr('hello',2,3), upper('abc');
