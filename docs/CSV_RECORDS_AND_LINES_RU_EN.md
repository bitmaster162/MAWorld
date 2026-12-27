# Строки, записи и ячейки CSV / CSV lines, records and cells

## RU

Физическая строка заканчивается на переводе строки или в конце файла. Логическая запись CSV состоит из полей и может занимать несколько строк. Даже если встроенный обработчик точно указал номера строк, значения ячеек нужно проверить отдельно.

Ниже четыре учебных примера. Ожидаемые результаты выведены из правил. Парсер и тесты производительности не запускались.

### Правила примера

- На входе обычный текст UTF-8 без заголовка. Запятая разделяет поля. В двойных кавычках запятая и перевод строки входят в значение поля. В таблице `\n` обозначает один перевод строки.
- Если тип передан явно, точное значение MIME `text/csv` выбирает построчное чтение. Если передано только имя, тип определяет таблица расширений. В этом примере в ней нет `.csv`, поэтому типом станет `application/octet-stream`. Обработка остановится до извлечения текста.
- Обработчик нумерует физические строки с 1, пропускает пустые строки и строки из одних пробельных символов. Каждая оставшаяся строка даёт один текстовый блок. Кавычки на границы этих блоков не влияют.

### Четыре проверки

| № | Вход и содержимое | Ожидаемые блоки | Что проверить отдельно |
|---|---|---|---|
| 1 | MIME `text/csv` · `1,"a,b"` | Один блок в строке 1 | Одна запись с двумя ячейками `1` и `a,b`. Запятая внутри кавычек остаётся в значении. |
| 2 | Только имя `data.csv` · те же байты, что в примере 1 | Ноль блоков. Построчное чтение не выбрано. | Причина в выборе обработчика. По нулю блоков нельзя судить, пуст ли файл. |
| 3 | MIME `text/csv` · `1,"a\nb"` | Два блока в строках 1 и 2 | Одна запись занимает строки 1–2. Вторая ячейка содержит `a\nb` с переводом строки внутри. |
| 4 | MIME `text/csv` · `1,a\n\n2,b` | Два блока в строках 1 и 3 | Если по правилам пустые строки между записями пропускаются, ожидаются две записи по две ячейки. Вторая запись начинается в строке 3. |

**Критерий приёмки.** Сопоставьте выбранный обработчик, границы записей, исходные номера строк, число и значения ячеек с эталоном. В примерах 3 и 4 ожидается по два блока, хотя структура данных различается. Точность извлечения ячеек остаётся неподтверждённой.

## EN

A physical line ends at a line break or the end of the file. A logical CSV record consists of fields and can span several lines. A native reader can therefore report accurate line numbers while leaving cell values unverified.

The four examples below are predictions from the stated rules. No parser or benchmark was run.

### Rules for this example

- The input is plain UTF-8 text with no header. Commas separate fields. Inside double quotes, commas and line breaks belong to the field value. In the table, `\n` represents one line break.
- When supplied explicitly, the exact MIME type `text/csv` selects a line reader. Given only a filename, the example looks up its extension. This lookup table has no entry for `.csv`, so the type defaults to `application/octet-stream` and processing stops before text extraction.
- The line reader emits one text block per nonblank physical line. It numbers lines from 1 before skipping empty or whitespace-only lines. Quotes have no effect on block boundaries.

### Four checks

| # | Input and content | Expected blocks | What to check separately |
|---|---|---|---|
| 1 | MIME `text/csv` · `1,"a,b"` | One block on line 1 | One record with two cells, `1` and `a,b`. The quoted comma stays in the value. |
| 2 | Filename `data.csv` only · same bytes as case 1 | Zero blocks. The type did not select the line reader. | Check the routing decision. Zero blocks cannot establish that the file is empty. |
| 3 | MIME `text/csv` · `1,"a\nb"` | Two blocks on lines 1 and 2 | One record spans lines 1–2. The second cell contains `a\nb` with the embedded line break. |
| 4 | MIME `text/csv` · `1,a\n\n2,b` | Two blocks on lines 1 and 3 | If the CSV dialect skips blank lines between records, expect two records of two cells each. The second record starts on line 3. |

**Acceptance criterion.** Compare the selected reader, record boundaries, cell counts and values, and original line numbers with a reference. Cases 3 and 4 predict the same block count for different data structures. Cell accuracy remains unverified.
