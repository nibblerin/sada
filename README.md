Допущения, которые я использовала без согласования:
1. Обновление таблиц при загрузке через airbyte: у всех пока full refresh для простоты, но понимаю, что для некоторых таблиц в прод стоит выбрать другой способ обновления, например инкрементальную загрузку по курсору
2. я переносила не все , а только ключевые (на мой взгляд) таблицы. например, я не включила отдельно партиции payment_p2026_* и views, во многом чтобы ускорить синхронизацию и сэкономить кредиты Snowflake
3. В staging model я беру все колонки из исходной таблицы + _airbyte_extracted_at
4. в документации dbt указано, что Staging models are the only place we'll use the source macro, and our staging models should have a 1-to-1 relationship to our source tables. That means for each source system table we’ll have a single staging model referencing it, acting as its entry point — staging it — for use downstream.
По заданию для слоев, следующих за staging, необходимо использовать bridge tables. Т.к. я не могу читать исходную таблицу в intermediate layer и выше, я добавила таблицу film_actor и film_category в staging (в ТЗ исчерпывающий список таблиц для staging, эти таблицы там не указаны)
5. Запросы для analytics основываются на запросах, которые я делала в рамках задания по SQL (они переписаны с т.з. best practice для dbt).Например, если фильм привязан к 2 или 3 категориям в film_category, он посчитается в каждой из них
6. Логику обработки промежуточных слоев я выбрала сама на основе перенесенных таблиц. Понимаю, что в реальном проекте (и по тексту задания тоже), такая логика обсуждается с бизнесом.
7. Data freshness checks: dbt source freshness --select source:pagila
![](screenshots/image1.png)