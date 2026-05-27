/*
2. Покупка пакетов
Комиссии за исходящие платежи в банке рассчитываются по следующей логике:

до 400 000 руб. в месяц клиент может переводить без комиссий.
При превышении этого лимита (даже 1 рубль) нужно покупать пакеты, которые дают право на перевод дополнительных 100 000 руб.
Стоимость пакета 2000 руб. – это комиссия, которую платит нам клиент.
Расчет осуществляется в рамках календарного месяца
Задача: Написать SQL-запрос, который для каждого платежа определяет комиссию,
которую клиент должен оплатить при совершении этого платежа. (К исходной таблице добавить столбец COMISS – сумму комиссии)

Исходные данные:
Таблица PAYMENTS – данные об исходящих платежах клиентов
•	CLIENT_ID - идентификатор клиента
•	PAY_DATE – время совершения платежа (в формате DATETIME)
•	PAY_SUM – сумма платежа
*/

with t1 as (
    select 
        CLIENT_ID,
        PAY_DATE,
        PAY_SUM,
        SUM(PAY_SUM) OVER(PARTITION BY CLIENT_ID, TO_CHAR(PAY_DATE, 'YYYY-MM') ORDER BY PAY_DATE) as running_sum
    from PAYMENTS
    )
    ,t2 as (
    select 
        CLIENT_ID,
        PAY_DATE,
        PAY_SUM,
        running_sum,
        CEIL(
            GREATEST((running_sum - 400000), 0) / 100000.0
            ) as packets_needed
    from t1
    )
    ,t3 as (
        select 
            CLIENT_ID,
            PAY_DATE,
            PAY_SUM,
            running_sum,
            packets_needed,
            LAG(packets_needed, 1, 0) OVER (
                PARTITION BY CLIENT_ID, TO_CHAR(PAY_DATE, 'YYYY-MM')
                ORDER BY PAY_DATE
            ) AS prev_packets
        FROM t2
    )
select
    CLIENT_ID,
    PAY_DATE,
    PAY_SUM,
    (packets_needed - prev_packets) * 2000 as COMISS
from t3

