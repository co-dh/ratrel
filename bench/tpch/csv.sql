-- The views of load.sql as csv/TABLE.csv. Tabs separate the fields and nothing is quoted: the reader refuses a text with a quote, and a tab would
-- make a field too many.
copy (from symbols) to 'csv/symbols.csv' (delimiter '\t', quote '');
copy (from customer) to 'csv/customer.csv' (delimiter '\t', quote '');
copy (from line) to 'csv/line.csv' (delimiter '\t', quote '');
copy (from nation) to 'csv/nation.csv' (delimiter '\t', quote '');
copy (from "order") to 'csv/order.csv' (delimiter '\t', quote '');
copy (from part) to 'csv/part.csv' (delimiter '\t', quote '');
copy (from offer) to 'csv/offer.csv' (delimiter '\t', quote '');
copy (from region) to 'csv/region.csv' (delimiter '\t', quote '');
copy (from supplier) to 'csv/supplier.csv' (delimiter '\t', quote '');
