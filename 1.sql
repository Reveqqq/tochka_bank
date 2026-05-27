/*
1. Сверка таблиц
Исходные данные
3 таблицы со следующими полями:
balances – данные об остатках баллов клиентов на начало каждого дня
•	CODE – идентификатор клиента
•	BAL_DATE – дата
•	VALUE – остаток баллов клиента CODE на дату BAL_DATE
benefit_points – данные о всех транзакциях начислений и трат баллов
•	CODE - идентификатор клиента
•	DIRECTION - принимает два значения: 1 - начисление и 0 - трата
•	CREATED_AT - дата начисления/траты
•	CUST_SUM - сумма начисления/траты
calendar – календарь (вспомогательная, можно обойтись без нее)
•	START_DATE – список всех дат со дня основания Точки по сегодняшний день
*/

/*
Задача: Написать SQL-запрос, который будет проверять, 
что таблицы benefit_balances и benefit_points согласованы между собой,
 т.е. для каждого клиента и всегда выполняется:
Остаток(t)=Остаток(t-1)+Начисления(t-1)-Траты(t-1)
*/

with agg_points as (
    select 
        CODE
        ,CREATED_AT -- считаем что формат даты совпадает с форматом BAL_DATE, иначе to_date(CREATED_AT) для каста в нужный формат
        ,SUM(case when DIRECTION = 1 then CUST_SUM else 0 end) as incomes
        ,SUM(case when DIRECTION = 0 then CUST_SUM else 0 end) as expenses
    from benefit_points
    group by CODE, CREATED_AT
    )
select 
    b1.CODE
    ,b1.BAL_DATE as t_1
    ,b2.BAL_DATE as t
    ,b1.VALUE as bal_t_1
    ,b2.VALUE as bal_t
    ,COALESCE(p.incomes, 0) as inc_t_1
    ,COALESCE(p.expenses, 0) as exp_t_1
    ,b1.VALUE + COALESCE(p.incomes, 0) - COALESCE(p.expenses, 0) as expected_balance
from balances b1 -- баланс на Т-1 
join balances b2 on -- баланс на Т
    b1.CODE = b2.CODE 
    and dateadd(day, 1, b1.BAL_DATE) = b2.BAL_DATE 
left join agg_points p on 
    b1.CODE = p.CODE 
    and b1.BAL_DATE = p.CREATED_AT
where 
    b2.VALUE <> b1.VALUE + COALESCE(p.incomes, 0) - COALESCE(p.expenses, 0);
    
