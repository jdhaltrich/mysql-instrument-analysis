use options;
delimiter //

create procedure instrument_analysis_03
(
in start_SP int
)

begin

drop table if exists options.instrument_analysis_03t;

create table options.instrument_analysis_03t
(
effective_date int(9) not null,
ric varchar(255) not null,
isin varchar(255) null,
instrument_code varchar(255) not null,
instrument_code_split varchar(255) not null,
instrument_type varchar(255) null,
strike decimal(25,10) null,
price decimal(25,10) null,
volume decimal(25,10) null,
open_interest decimal(25,10) null,
net decimal(25,10) null,
bid decimal(25,10) null,
ask decimal(25,10) null,
implied_volatility decimal(25,10) null,
delta decimal(25,10) null,
gamma decimal(25,10) null,
expiration_date int(9) null,
split_factor_first decimal(25,10) null,
split_factor_last decimal(25,10) null,
relative_split_factor decimal(25,10) null,
latest_split_date int(9) null,
new_strike decimal(25,10) null,
status_flag tinyint null,
flag_no_price_cboe tinyint null,
root_opening_price decimal(25,10) null,
root_maximum_price decimal(25,10) null,
root_minimum_price decimal(25,10) null,
root_price decimal(25,10) null,
root_volume decimal(25,10) null,
SP_run_start int not null,

constraint primary_key
primary key (instrument_code_split asc, effective_date asc)

);

insert into options.instrument_analysis_03t

(
select

effective_date,
ric,
isin,
instrument_code,
instrument_code_split,
instrument_type,
strike,
price,
volume,
open_interest,
net,
bid,
ask,
implied_volatility,
delta,
gamma,
expiration_date,
split_factor_first,
split_factor_last,
relative_split_factor,
latest_split_date,
new_strike,
status_flag,
flag_no_price_cboe,
root_opening_price,
root_maximum_price,
root_minimum_price,
root_price,
root_volume,
start_SP as SP_run_start

from
    options.instrument_analysis_02t

    where status_flag = 0

    order by

    instrument_code_split,
    effective_date

)

;

end

