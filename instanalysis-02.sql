use options;
delimiter //

create procedure instrument_analysis_02
(
in lookup_date_1 int,
in lookup_date_2 int
)

begin

call instrument_analysis_01(lookup_date_1,lookup_date_2);

drop table if exists options.instrument_analysis_02t;

create table options.instrument_analysis_02t
(
effective_date int(9) not null,
ric varchar(255) not null,
isin varchar(255) null,
instrument_code varchar(255) null,
instrument_code_split varchar(255) null,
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
root_volume decimal(25,10) null

);

insert into options.instrument_analysis_02t

(
select

a.effective_date,
a.ric,
b.isin,
a.instrument_code,
a.instrument_code_split,
a.instrument_type,
a.strike,
a.price,
a.volume,
a.open_interest,
a.net,
a.bid,
a.ask,
a.implied_volatility,
a.delta,
a.gamma,
a.expiration_date,
a.split_factor_first,
a.split_factor_last,
a.relative_split_factor,
a.latest_split_date,
a.new_strike,
a.status_flag,
a.flag_no_price_cboe,
b.precio_apertura as root_opening_price,
b.precio_maximo as root_maximum_price,
b.precio_minimo as root_minimum_price,
b.precio_cierre as root_price,
b.volumen_negociado as root_volume

from

    (
    select

    r.fecha_id as effective_date,
    r.ric,
    r.instrument_code,
    r.instrument_code_split,
    w.instrument_type,
    w.strike,
    w.price,
    w.volume,
    w.open_interest,
    w.net,
    w.bid,
    w.ask,
    w.implied_volatility,
    w.delta,
    w.gamma,
    w.expiration_date,
    w.split_factor_first,
    w.split_factor_last,
    w.relative_split_factor,
    w.latest_split_date,
    w.new_strike,
    r.status_flag,
    case when w.price is null then 1 else 0 end as flag_no_price_cboe

    from

        (
        select

        n.fecha_id,
        n.ric,
        n.instrument_code,
        n.instrument_code_split,
        n.min_date,
        n.max_date,
        n.status_flag

        from

            (
            select

            k.fecha_id,
            x.ric,
            x.instrument_code,
            x.instrument_code_split,
            x.min_date,
            x.max_date,
            case when k.fecha_id<x.min_date then 1 else case when k.fecha_id between x.min_date and x.max_date then 0 else 2 end end as status_flag

            from

                (
                select

                fecha_id

                from
                    options.master_operaciones

                    where fecha_id between lookup_date_1 and lookup_date_2 and cboe=1
                ) k

                join

                (
                select

                snm_x.ric,
                snm_x.instrument_code,
                snm_x.instrument_code_split,
                min(snm_x.effective_date) as min_date,
                max(snm_x.effective_date) as max_date


                from

                    (
                    select

                    cd_x.effective_date,
                    cd_x.RIC,
                    cd_x.instrument_code,
                    case when cd_x.expiration_date<cd_x.latest_split_date then cd_x.instrument_code else case when cd_x.effective_date<=cd_x.latest_split_date then cd_x.pre_code_2 else cd_x.instrument_code end end as instrument_code_split

                    from

                        (

                        select

                        kr_x.effective_date,
                        kr_x.RIC,
                        kr_x.instrument_code,
                        kr_x.strike,
                        kr_x.expiration_date,
                        kr_x.split_factor_first,
                        kr_x.split_factor_last,
                        kr_x.relative_split_factor,
                        kr_x.latest_split_date,
                        kr_x.new_strike,
                        kr_x.pre_code,
                        concat(left(kr_x.instrument_code,char_length(kr_x.instrument_code)-8),concat(repeat(0,8-char_length(kr_x.pre_code)),kr_x.pre_code)) as pre_code_2

                        from

                            (
                            select

                            EXP_1_x.effective_date,
                            EXP_1_x.RIC,
                            EXP_1_x.instrument_code,
                            EXP_1_x.strike,
                            EXP_1_x.expiration_date,
                            EXP_1_x.split_factor_first,
                            EXP_1_x.split_factor_last,
                            EXP_1_x.split_factor_last/EXP_1_x.split_factor_first as relative_split_factor,
                            case when NAD_x.latest_split_date is null then 0 else NAD_x.latest_split_date end as latest_split_date,
                            case when (EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100-floor((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)<.5 then floor((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)/100 else ceiling((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)/100 end as new_strike,
                            floor((case when (EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100-floor((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)<.5 then floor((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)/100 else ceiling((EXP_1_x.strike/(EXP_1_x.split_factor_last/EXP_1_x.split_factor_first))*100)/100 end)*1000) as pre_code


                            from

                                (
                                select

                                kgb_x.effective_date,
                                kgb_x.RIC,
                                kgb_x.instrument_code,
                                kgb_x.strike,
                                kgb_x.expiration_date,
                                case when kbr_x.cumulative_factor is null then 1 else kbr_x.cumulative_factor end as split_factor_first,
                                kgb_x.split_factor_last

                                from

                                    (
                                    select

                                    ak_x.effective_date,
                                    ak_x.RIC,
                                    ak_x.instrument_code,
                                    ak_x.strike,
                                    ak_x.expiration_date,
                                    case when mk_x.cumulative_factor is null then 1 else mk_x.cumulative_factor end as split_factor_last

                                    from

                                        (
                                        select

                                        effective_date,
                                        RIC,
                                        instrument_code,
                                        strike,
                                        expiration_date

                                        from
                                            options.master_cboe_options

                                            where effective_date between lookup_date_1 and lookup_date_2

                                            and instrument_code in

                                            (
                                            select instrument_code
                                            from
                                                options.instruments_list_temp_2
                                            )

                                        ) ak_x

                                        left join

                                        (
                                        select

                                        m_1_x.ric,
                                        m_2_x.cumulative_factor

                                        from

                                            (
                                            select

                                            max(effective_date) as fecha_ultimo_factor,
                                            ric

                                            from
                                                options.stocks_split_factor

                                                where effective_date<=lookup_date_2

                                                group by

                                                ric

                                            ) m_1_x

                                            left join

                                            (
                                            select

                                            effective_date,
                                            ric,
                                            cumulative_factor

                                            from 
                                                options.stocks_split_factor

                                            ) m_2_x

                                            on m_1_x.fecha_ultimo_factor=m_2_x.effective_date
                                            and m_1_x.ric=m_2_x.ric
                                        ) mk_x

                                        on ak_x.RIC=mk_x.RIC

                                ) kgb_x

                                left join

                                (
                                select

                                effective_date,
                                ric,
                                cumulative_factor

                                from
                                    options.stocks_split_factor

                                ) kbr_x

                                on kgb_x.effective_date=kbr_x.effective_date
                                and kgb_x.RIC=kbr_x.ric

                            ) EXP_1_x


                            left join


                            (
                            select

                            ric,
                            max(effective_date) as latest_split_date

                            from
                                options.master_stock_splits

                                where effective_date between lookup_date_1 and lookup_date_2

                                group by ric
                            ) NAD_x

                            on EXP_1_x.RIC=NAD_x.ric
                        ) kr_x
                    ) cd_x
                ) snm_x

                group by

                snm_x.ric,
                snm_x.instrument_code,
                snm_x.instrument_code_split
                ) x
        ) n

        where status_flag in (0,1)

    ) r

    left join

    (
    select

    cd_1.effective_date,
    cd_1.RIC,
    cd_1.instrument_code,
    case when cd_1.expiration_date<cd_1.latest_split_date then cd_1.instrument_code else case when cd_1.effective_date<=cd_1.latest_split_date then cd_1.pre_code_2 else cd_1.instrument_code end end as instrument_code_split,
    cd_1.instrument_type,
    cd_1.strike,
    cd_1.price,
    cd_1.volume,
    cd_1.open_interest,
    cd_1.net,
    cd_1.bid,
    cd_1.ask,
    cd_1.implied_volatility,
    cd_1.delta,
    cd_1.gamma,
    cd_1.expiration_date,
    cd_1.split_factor_first,
    cd_1.split_factor_last,
    cd_1.relative_split_factor,
    cd_1.latest_split_date,
    cd_1.new_strike

    from

        (

        select

        kr_1.effective_date,
        kr_1.RIC,
        kr_1.instrument_code,
        kr_1.instrument_type,
        kr_1.strike,
        kr_1.price,
        kr_1.volume,
        kr_1.open_interest,
        kr_1.net,
        kr_1.bid,
        kr_1.ask,
        kr_1.implied_volatility,
        kr_1.delta,
        kr_1.gamma,
        kr_1.expiration_date,
        kr_1.split_factor_first,
        kr_1.split_factor_last,
        kr_1.relative_split_factor,
        kr_1.latest_split_date,
        kr_1.new_strike,
        kr_1.pre_code,
concat(left(kr_1.instrument_code,char_length(kr_1.instrument_code)-8),concat(repeat(0,8-char_length(kr_1.pre_code)),kr_1.pre_code)) as pre_code_2

        from

            (
            select

            EXP_1_1.effective_date,
            EXP_1_1.RIC,
            EXP_1_1.instrument_code,
            EXP_1_1.instrument_type,
            EXP_1_1.strike,
            EXP_1_1.price,
            EXP_1_1.volume,
            EXP_1_1.open_interest,
            EXP_1_1.net,
            EXP_1_1.bid,
            EXP_1_1.ask,
            EXP_1_1.implied_volatility,
            EXP_1_1.delta,
            EXP_1_1.gamma,
            EXP_1_1.expiration_date,
            EXP_1_1.split_factor_first,
            EXP_1_1.split_factor_last,
            EXP_1_1.split_factor_last/EXP_1_1.split_factor_first as relative_split_factor,
            case when NAD_1.latest_split_date is null then 0 else NAD_1.latest_split_date end as latest_split_date,
            case when (EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100-floor((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)<.5 then floor((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)/100 else ceiling((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)/100 end as new_strike,
            floor((case when (EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100-floor((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)<.5 then floor((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)/100 else ceiling((EXP_1_1.strike/(EXP_1_1.split_factor_last/EXP_1_1.split_factor_first))*100)/100 end)*1000) as pre_code


            from

                (
                select

                kgb_1.effective_date,
                kgb_1.RIC,
                kgb_1.instrument_code,
                kgb_1.instrument_type,
                kgb_1.strike,
                kgb_1.price,
                kgb_1.volume,
                kgb_1.open_interest,
                kgb_1.net,
                kgb_1.bid,
                kgb_1.ask,
                kgb_1.implied_volatility,
                kgb_1.delta,
                kgb_1.gamma,
                kgb_1.expiration_date,
                case when kbr_1.cumulative_factor is null then 1 else kbr_1.cumulative_factor end as split_factor_first,
                kgb_1.split_factor_last

                from

                    (
                    select

                    ak_1.effective_date,
                    ak_1.RIC,
                    ak_1.instrument_code,
                    ak_1.instrument_type,
                    ak_1.strike,
                    ak_1.price,
                    ak_1.volume,
                    ak_1.open_interest,
                    ak_1.net,
                    ak_1.bid,
                    ak_1.ask,
                    ak_1.implied_volatility,
                    ak_1.delta,
                    ak_1.gamma,
                    ak_1.expiration_date,
                    case when mk_1.cumulative_factor is null then 1 else mk_1.cumulative_factor end as split_factor_last

                        from

                            (
                            select

                            effective_date,
                            RIC,
                            instrument_code,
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
                            expiration_date

                            from
                                options.master_cboe_options

                                where effective_date between lookup_date_1 and lookup_date_2

                                and instrument_code in

                                (
                                select instrument_code
                                from
                                    options.instruments_list_temp_2
                                )

                            ) ak_1


                            left join


                            (
                            select

                            m_1_1.ric,
                            m_2_1.cumulative_factor

                            from

                                (
                                select

                                max(effective_date) as fecha_ultimo_factor,
                                ric

                                from
                                    options.stocks_split_factor

                                    where effective_date<=lookup_date_2


                                    group by

                                    ric

                                ) m_1_1


                                left join


                                (
                                select

                                effective_date,
                                ric,
                                cumulative_factor

                                from
                                    options.stocks_split_factor

                                ) m_2_1

                                on m_1_1.fecha_ultimo_factor=m_2_1.effective_date
                                and m_1_1.ric=m_2_1.ric
                            ) mk_1

                            on ak_1.RIC=mk_1.RIC

                ) kgb_1


                left join


                (
                select

                effective_date,
                ric,
                cumulative_factor

                from
                    options.stocks_split_factor

                ) kbr_1

                on kgb_1.effective_date=kbr_1.effective_date
                and kgb_1.RIC=kbr_1.ric

            ) EXP_1_1


            left join


            (
            select

            ric,
            max(effective_date) as latest_split_date

            from
                options.master_stock_splits

                where effective_date between lookup_date_1 and lookup_date_2

                group by ric
            ) NAD_1

            on EXP_1_1.RIC=NAD_1.ric
        ) kr_1
    ) cd_1
    ) w

    on r.fecha_id=w.effective_date
    and r.ric=w.ric
    and r.instrument_code=w.instrument_code
    and r.instrument_code_split=w.instrument_code_split
) a

inner join

options.instrument_analysis_01t b

on a.effective_date=b.effective_date
and a.ric=b.ric

union all

select

aa.effective_date,
aa.ric,
bb.isin,
aa.instrument_code,
aa.instrument_code_split,
aa.instrument_type,
aa.strike,
aa.price,
aa.volume,
aa.open_interest,
aa.net,
aa.bid,
aa.ask,
aa.implied_volatility,
aa.delta,
aa.gamma,
aa.expiration_date,
aa.split_factor_first,
aa.split_factor_last,
aa.relative_split_factor,
aa.latest_split_date,
aa.new_strike,
aa.status_flag,
aa.flag_no_price_cboe,
bb.precio_apertura as root_opening_price,
bb.precio_maximo as root_maximum_price,
bb.precio_minimo as root_minimum_price,
bb.precio_cierre as root_price,
bb.volumen_negociado as root_volume

from

    (
    select

    rr.fecha_id as effective_date,
    rr.ric,
    rr.instrument_code,
    rr.instrument_code_split,
    ww.instrument_type,
    ww.strike,
    ww.price,
    ww.volume,
    ww.open_interest,
    ww.net,
    ww.bid,
    ww.ask,
    ww.implied_volatility,
    ww.delta,
    ww.gamma,
    ww.expiration_date,
    ww.split_factor_first,
    ww.split_factor_last,
    ww.relative_split_factor,
    ww.latest_split_date,
    ww.new_strike,
    rr.status_flag,
    case when ww.price is null then 1 else 0 end as flag_no_price_cboe

    from

        (
        select

        nn.fecha_id,
        nn.ric,
        nn.instrument_code,
        nn.instrument_code_split,
        nn.min_date,
        nn.max_date,
        nn.status_flag


        from

            (
            select

            kk.fecha_id,
            xx.ric,
            xx.instrument_code,
            xx.instrument_code_split,
            xx.min_date,
            xx.max_date,
            case when kk.fecha_id<xx.min_date then 1 else case when kk.fecha_id between xx.min_date and xx.max_date then 0 else 2 end end as status_flag

            from

                (
                select

                fecha_id

                from
                    options.master_operaciones

                    where fecha_id between lookup_date_1 and lookup_date_2 and cboe=1
                ) kk

                join

                (
                select

                snm_xx.ric,
                snm_xx.instrument_code,
                snm_xx.instrument_code_split,
                min(snm_xx.effective_date) as min_date,
                max(snm_xx.effective_date) as max_date


                from

                    (
                    select

                    cd_xx.effective_date,
                    cd_xx.RIC,
                    cd_xx.instrument_code,
                    case when cd_xx.expiration_date<cd_xx.latest_split_date then cd_xx.instrument_code else case when cd_xx.effective_date<=cd_xx.latest_split_date then cd_xx.pre_code_2 else cd_xx.instrument_code end end as instrument_code_split

                    from

                        (

                        select

                        kr_xx.effective_date,
                        kr_xx.RIC,
                        kr_xx.instrument_code,
                        kr_xx.strike,
                        kr_xx.expiration_date,
                        kr_xx.split_factor_first,
                        kr_xx.split_factor_last,
                        kr_xx.relative_split_factor,
                        kr_xx.latest_split_date,
                        kr_xx.new_strike,
                        kr_xx.pre_code,
                        concat(left(kr_xx.instrument_code,char_length(kr_xx.instrument_code)-8),concat(repeat(0,8-char_length(kr_xx.pre_code)),kr_xx.pre_code)) as pre_code_2

                        from

                                (
                            select

                            EXP_1_xx.effective_date,
                            EXP_1_xx.RIC,
                            EXP_1_xx.instrument_code,
                            EXP_1_xx.strike,
                            EXP_1_xx.expiration_date,
                            EXP_1_xx.split_factor_first,
                            EXP_1_xx.split_factor_last,
                            EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first as relative_split_factor,
                            case when NAD_xx.latest_split_date is null then 0 else NAD_xx.latest_split_date end as latest_split_date,
                            case when (EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100-floor((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)<.5 then floor((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)/100 else ceiling((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)/100 end as new_strike,
                            floor((case when (EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100-floor((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)<.5 then floor((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)/100 else ceiling((EXP_1_xx.strike/(EXP_1_xx.split_factor_last/EXP_1_xx.split_factor_first))*100)/100 end)*1000) as pre_code


                            from

                                (
                                select

                                kgb_xx.effective_date,
                                kgb_xx.RIC,
                                kgb_xx.instrument_code,
                                kgb_xx.strike,
                                kgb_xx.expiration_date,
                                case when kbr_xx.cumulative_factor is null then 1 else kbr_xx.cumulative_factor end as split_factor_first,
                                kgb_xx.split_factor_last

                                from

                                    (
                                    select

                                    ak_xx.effective_date,
                                    ak_xx.RIC,
                                    ak_xx.instrument_code,
                                    ak_xx.strike,
                                    ak_xx.expiration_date,
                                    case when mk_xx.cumulative_factor is null then 1 else mk_xx.cumulative_factor end as split_factor_last

                                    from

                                        (
                                        select

                                        effective_date,
                                        RIC,
                                        instrument_code,
                                        strike,
                                        expiration_date

                                        from
                                            options.master_cboe_options

                                            where effective_date between lookup_date_1 and lookup_date_2

                                            and instrument_code in

                                            (
                                            select instrument_code
                                            from
                                                options.instruments_list_temp_2
                                            )

                                        ) ak_xx


                                        left join


                                        (
                                        select

                                        m_1_xx.ric,
                                        m_2_xx.cumulative_factor

                                        from

                                            (
                                            select

                                            max(effective_date) as fecha_ultimo_factor,
                                            ric

                                            from
                                                options.stocks_split_factor

                                            where effective_date<=lookup_date_2


                                            group by

                                            ric

                                            ) m_1_xx


                                            left join


                                            (
                                            select

                                            effective_date,
                                            ric,
                                            cumulative_factor

                                            from
                                                options.stocks_split_factor

                                            ) m_2_xx

                                            on m_1_xx.fecha_ultimo_factor=m_2_xx.effective_date
                                            and m_1_xx.ric=m_2_xx.ric
                                        ) mk_xx

                                        on ak_xx.RIC=mk_xx.RIC

                                ) kgb_xx


                                left join


                                (
                                select

                                effective_date,
                                ric,
                                cumulative_factor

                                from
                                    options.stocks_split_factor

                                ) kbr_xx

                                on kgb_xx.effective_date=kbr_xx.effective_date
                                and kgb_xx.RIC=kbr_xx.ric

                            ) EXP_1_xx


                            left join


                            (
                            select

                            ric,
                            max(effective_date) as latest_split_date

                            from
                                options.master_stock_splits

                                where effective_date between lookup_date_1 and lookup_date_2

                                group by ric
                            ) NAD_xx

                            on EXP_1_xx.RIC=NAD_xx.ric
                        ) kr_xx
                    ) cd_xx
                ) snm_xx

                group by

                snm_xx.ric,
                snm_xx.instrument_code,
                snm_xx.instrument_code_split
                ) xx
        ) nn

        where status_flag in (0,1)

    ) rr

    left join

    (
    select

    cd_2.effective_date,
    cd_2.RIC,
    cd_2.instrument_code,
    case when cd_2.expiration_date<cd_2.latest_split_date then cd_2.instrument_code else case when cd_2.effective_date<=cd_2.latest_split_date then cd_2.pre_code_2 else cd_2.instrument_code end end as instrument_code_split,
    cd_2.instrument_type,
    cd_2.strike,
    cd_2.price,
    cd_2.volume,
    cd_2.open_interest,
    cd_2.net,
    cd_2.bid,
    cd_2.ask,
    cd_2.implied_volatility,
    cd_2.delta,
    cd_2.gamma,
    cd_2.expiration_date,
    cd_2.split_factor_first,
    cd_2.split_factor_last,
    cd_2.relative_split_factor,
    cd_2.latest_split_date,
    cd_2.new_strike


    from

        (

        select

        kr_2.effective_date,
        kr_2.RIC,
        kr_2.instrument_code,
        kr_2.instrument_type,
        kr_2.strike,
        kr_2.price,
        kr_2.volume,
        kr_2.open_interest,
        kr_2.net,
        kr_2.bid,
        kr_2.ask,
        kr_2.implied_volatility,
        kr_2.delta,
        kr_2.gamma,
        kr_2.expiration_date,
        kr_2.split_factor_first,
        kr_2.split_factor_last,
        kr_2.relative_split_factor,
        kr_2.latest_split_date,
        kr_2.new_strike,
        kr_2.pre_code,
        concat(left(kr_2.instrument_code,char_length(kr_2.instrument_code)-8),concat(repeat(0,8-char_length(kr_2.pre_code)),kr_2.pre_code)) as pre_code_2

        from

            (
            select

            EXP_1_2.effective_date,
            EXP_1_2.RIC,
            EXP_1_2.instrument_code,
            EXP_1_2.instrument_type,
            EXP_1_2.strike,
            EXP_1_2.price,
            EXP_1_2.volume,
            EXP_1_2.open_interest,
            EXP_1_2.net,
            EXP_1_2.bid,
            EXP_1_2.ask,
            EXP_1_2.implied_volatility,
            EXP_1_2.delta,
            EXP_1_2.gamma,
            EXP_1_2.expiration_date,
            EXP_1_2.split_factor_first,
            EXP_1_2.split_factor_last,
            EXP_1_2.split_factor_last/EXP_1_2.split_factor_first as relative_split_factor,
            case when NAD_2.latest_split_date is null then 0 else NAD_2.latest_split_date end as latest_split_date,
            case when (EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100-floor((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)<.5 then floor((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)/100 else ceiling((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)/100 end as new_strike,
            floor((case when (EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100-floor((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)<.5 then floor((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)/100 else ceiling((EXP_1_2.strike/(EXP_1_2.split_factor_last/EXP_1_2.split_factor_first))*100)/100 end)*1000) as pre_code


            from

                (
                select

                kgb_2.effective_date,
                kgb_2.RIC,
                kgb_2.instrument_code,
                kgb_2.instrument_type,
                kgb_2.strike,
                kgb_2.price,
                kgb_2.volume,
                kgb_2.open_interest,
                kgb_2.net,
                kgb_2.bid,
                kgb_2.ask,
                kgb_2.implied_volatility,
                kgb_2.delta,
                kgb_2.gamma,
                kgb_2.expiration_date,
                case when kbr_2.cumulative_factor is null then 1 else kbr_2.cumulative_factor end as split_factor_first,
                kgb_2.split_factor_last

                from

                    (
                    select

                    ak_2.effective_date,
                    ak_2.RIC,
                    ak_2.instrument_code,
                    ak_2.instrument_type,
                    ak_2.strike,
                    ak_2.price,
                    ak_2.volume,
                    ak_2.open_interest,
                    ak_2.net,
                    ak_2.bid,
                    ak_2.ask,
                    ak_2.implied_volatility,
                    ak_2.delta,
                    ak_2.gamma,
                    ak_2.expiration_date,
                    case when mk_2.cumulative_factor is null then 1 else mk_2.cumulative_factor end as split_factor_last

                    from

                        (
                        select

                        effective_date,
                        RIC,
                        instrument_code,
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
                        expiration_date

                        from
                            options.master_cboe_options

                            where effective_date between lookup_date_1 and lookup_date_2

                            and instrument_code in

                            (
                            select instrument_code
                            from
                                options.instruments_list_temp_2
                            )

                        ) ak_2


                        left join


                        (
                        select

                        m_1_2.ric,
                        m_2_2.cumulative_factor

                        from

                            (
                            select

                            max(effective_date) as fecha_ultimo_factor,
                            ric

                            from
                                options.stocks_split_factor

                            where effective_date<=lookup_date_2


                            group by

                            ric

                            ) m_1_2

                            left join


                            (
                            select

                            effective_date,
                            ric,
                            cumulative_factor

                            from
                                options.stocks_split_factor

                            ) m_2_2

                            on m_1_2.fecha_ultimo_factor=m_2_2.effective_date
                            and m_1_2.ric=m_2_2.ric
                        ) mk_2

                        on ak_2.RIC=mk_2.RIC

                ) kgb_2


                left join


                (
                select

                effective_date,
                ric,
                cumulative_factor

                from
                    options.stocks_split_factor

                ) kbr_2

                on kgb_2.effective_date=kbr_2.effective_date
                and kgb_2.RIC=kbr_2.ric

            ) EXP_1_2


            left join


            (
            select

            ric,
            max(effective_date) as latest_split_date

            from
                options.master_stock_splits

                where effective_date between lookup_date_1 and lookup_date_2

                group by ric
            ) NAD_2

            on EXP_1_2.RIC=NAD_2.ric
        ) kr_2
    ) cd_2
    ) ww

    on rr.fecha_id=ww.effective_date
    and rr.ric=ww.ric
    and rr.instrument_code=ww.instrument_code
    and rr.instrument_code_split=ww.instrument_code_split
) aa

left join

options.instrument_analysis_01t bb

on aa.effective_date=bb.effective_date
and aa.ric=bb.ric

where bb.effective_date is null

union all

select

bbb.effective_date,
bbb.ric,
bbb.isin,
aaa.instrument_code,
aaa.instrument_code_split,
aaa.instrument_type,
aaa.strike,
aaa.price,
aaa.volume,
aaa.open_interest,
aaa.net,
aaa.bid,
aaa.ask,
aaa.implied_volatility,
aaa.delta,
aaa.gamma,
aaa.expiration_date,
aaa.split_factor_first,
aaa.split_factor_last,
aaa.relative_split_factor,
aaa.latest_split_date,
aaa.new_strike,
aaa.status_flag,
aaa.flag_no_price_cboe,
bbb.precio_apertura as root_opening_price,
bbb.precio_maximo as root_maximum_price,
bbb.precio_minimo as root_minimum_price,
bbb.precio_cierre as root_price,
bbb.volumen_negociado as root_volume

    from

    (
    select

    rrr.fecha_id as effective_date,
    rrr.ric,
    rrr.instrument_code,
    rrr.instrument_code_split,
    www.instrument_type,
    www.strike,
    www.price,
    www.volume,
    www.open_interest,
    www.net,
    www.bid,
    www.ask,
    www.implied_volatility,
    www.delta,
    www.gamma,
    www.expiration_date,
    www.split_factor_first,
    www.split_factor_last,
    www.relative_split_factor,
    www.latest_split_date,
    www.new_strike,
    rrr.status_flag,
    case when www.price is null then 1 else 0 end as flag_no_price_cboe

    from

        (
        select

        nnn.fecha_id,
        nnn.ric,
        nnn.instrument_code,
        nnn.instrument_code_split,
        nnn.min_date,
        nnn.max_date,
        nnn.status_flag


        from

            (
            select

            kkk.fecha_id,
            xxx.ric,
            xxx.instrument_code,
            xxx.instrument_code_split,
            xxx.min_date,
            xxx.max_date,
            case when kkk.fecha_id<xxx.min_date then 1 else case when kkk.fecha_id between xxx.min_date and xxx.max_date then 0 else 2 end end as status_flag

            from

                (
                select

                fecha_id

                from
                    options.master_operaciones

                    where fecha_id between lookup_date_1 and lookup_date_2 and cboe=1
                ) kkk

                join

                (
                select

                snm_xxx.ric,
                snm_xxx.instrument_code,
                snm_xxx.instrument_code_split,
                min(snm_xxx.effective_date) as min_date,
                max(snm_xxx.effective_date) as max_date


                from

                    (
                    select

                    cd_xxx.effective_date,
                    cd_xxx.RIC,
                    cd_xxx.instrument_code,
                    case when cd_xxx.expiration_date<cd_xxx.latest_split_date then cd_xxx.instrument_code else case when cd_xxx.effective_date<=cd_xxx.latest_split_date then cd_xxx.pre_code_2 else cd_xxx.instrument_code end end as instrument_code_split

                    from

                        (

                        select

                        kr_xxx.effective_date,
                        kr_xxx.RIC,
                        kr_xxx.instrument_code,
                        kr_xxx.strike,
                        kr_xxx.expiration_date,
                        kr_xxx.split_factor_first,
                        kr_xxx.split_factor_last,
                        kr_xxx.relative_split_factor,
                        kr_xxx.latest_split_date,
                        kr_xxx.new_strike,
                        kr_xxx.pre_code,
                        concat(left(kr_xxx.instrument_code,char_length(kr_xxx.instrument_code)-8),concat(repeat(0,8-char_length(kr_xxx.pre_code)),kr_xxx.pre_code)) as pre_code_2

                        from

                            (
                            select

                            EXP_1_xxx.effective_date,
                            EXP_1_xxx.RIC,
                            EXP_1_xxx.instrument_code,
                            EXP_1_xxx.strike,
                            EXP_1_xxx.expiration_date,
                            EXP_1_xxx.split_factor_first,
                            EXP_1_xxx.split_factor_last,
                            EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first as relative_split_factor,
                            case when NAD_xxx.latest_split_date is null then 0 else NAD_xxx.latest_split_date end as latest_split_date,
                            case when (EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100-floor((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)<.5 then floor((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)/100 else ceiling((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)/100 end as new_strike,
                            floor((case when (EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100-floor((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)<.5 then floor((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)/100 else ceiling((EXP_1_xxx.strike/(EXP_1_xxx.split_factor_last/EXP_1_xxx.split_factor_first))*100)/100 end)*1000) as pre_code


                            from

                                (
                                select

                                kgb_xxx.effective_date,
                                kgb_xxx.RIC,
                                kgb_xxx.instrument_code,
                                kgb_xxx.strike,
                                kgb_xxx.expiration_date,
                                case when kbr_xxx.cumulative_factor is null then 1 else kbr_xxx.cumulative_factor end as split_factor_first,
                                kgb_xxx.split_factor_last

                                from

                                    (
                                    select

                                    ak_xxx.effective_date,
                                    ak_xxx.RIC,
                                    ak_xxx.instrument_code,
                                    ak_xxx.strike,
                                    ak_xxx.expiration_date,
                                    case when mk_xxx.cumulative_factor is null then 1 else mk_xxx.cumulative_factor end as split_factor_last

                                    from

                                        (
                                        select

                                        effective_date,
                                        RIC,
                                        instrument_code,
                                        strike,
                                        expiration_date

                                        from
                                            options.master_cboe_options

                                            where effective_date between lookup_date_1 and lookup_date_2

                                            and instrument_code in

                                            (
                                            select instrument_code
                                            from
                                                options.instruments_list_temp_2
                                            )

                                    ) ak_xxx

                                    left join


                                    (
                                    select

                                    m_1_xxx.ric,
                                    m_2_xxx.cumulative_factor

                                    from

                                        (
                                        select

                                        max(effective_date) as fecha_ultimo_factor,
                                        ric

                                        from
                                            options.stocks_split_factor

                                        where effective_date<=lookup_date_2

                                        group by

                                        ric

                                        ) m_1_xxx

                                        left join


                                        (
                                        select

                                        effective_date,
                                        ric,
                                        cumulative_factor

                                        from
                                            options.stocks_split_factor

                                        ) m_2_xxx

                                        on m_1_xxx.fecha_ultimo_factor=m_2_xxx.effective_date
                                        and m_1_xxx.ric=m_2_xxx.ric
                                    ) mk_xxx

                                    on ak_xxx.RIC=mk_xxx.RIC

                                ) kgb_xxx


                                left join


                                (
                                select

                                effective_date,
                                ric,
                                cumulative_factor

                                from
                                    options.stocks_split_factor

                                ) kbr_xxx

                                on kgb_xxx.effective_date=kbr_xxx.effective_date
                                and kgb_xxx.RIC=kbr_xxx.ric

                            ) EXP_1_xxx

                            left join

                            (
                            select

                            ric,
                            max(effective_date) as latest_split_date

                            from
                                options.master_stock_splits

                                where effective_date between lookup_date_1 and lookup_date_2

                                group by ric
                            ) NAD_xxx

                            on EXP_1_xxx.RIC=NAD_xxx.ric
                        ) kr_xxx
                    ) cd_xxx
                ) snm_xxx

                group by

                snm_xxx.ric,
                snm_xxx.instrument_code,
                snm_xxx.instrument_code_split
            ) xxx
        ) nnn

        where status_flag in (0,1)

    ) rrr

    left join

    (
    select

    cd_3.effective_date,
    cd_3.RIC,
    cd_3.instrument_code,
    case when cd_3.expiration_date<cd_3.latest_split_date then cd_3.instrument_code else case when cd_3.effective_date<=cd_3.latest_split_date then cd_3.pre_code_2 else cd_3.instrument_code end end as instrument_code_split,
    cd_3.instrument_type,
    cd_3.strike,
    cd_3.price,
    cd_3.volume,
    cd_3.open_interest,
    cd_3.net,
    cd_3.bid,
    cd_3.ask,
    cd_3.implied_volatility,
    cd_3.delta,
    cd_3.gamma,
    cd_3.expiration_date,
    cd_3.split_factor_first,
    cd_3.split_factor_last,
    cd_3.relative_split_factor,
    cd_3.latest_split_date,
    cd_3.new_strike


    from

        (

        select

        kr_3.effective_date,
        kr_3.RIC,
        kr_3.instrument_code,
        kr_3.instrument_type,
        kr_3.strike,
        kr_3.price,
        kr_3.volume,
        kr_3.open_interest,
        kr_3.net,
        kr_3.bid,
        kr_3.ask,
        kr_3.implied_volatility,
        kr_3.delta,
        kr_3.gamma,
        kr_3.expiration_date,
        kr_3.split_factor_first,
        kr_3.split_factor_last,
        kr_3.relative_split_factor,
        kr_3.latest_split_date,
        kr_3.new_strike,
        kr_3.pre_code,
        concat(left(kr_3.instrument_code,char_length(kr_3.instrument_code)-8),concat(repeat(0,8-char_length(kr_3.pre_code)),kr_3.pre_code)) as pre_code_2

        from

            (
            select

            EXP_1_3.effective_date,
            EXP_1_3.RIC,
            EXP_1_3.instrument_code,
            EXP_1_3.instrument_type,
            EXP_1_3.strike,
            EXP_1_3.price,
            EXP_1_3.volume,
            EXP_1_3.open_interest,
            EXP_1_3.net,
            EXP_1_3.bid,
            EXP_1_3.ask,
            EXP_1_3.implied_volatility,
            EXP_1_3.delta,
            EXP_1_3.gamma,
            EXP_1_3.expiration_date,
            EXP_1_3.split_factor_first,
            EXP_1_3.split_factor_last,
            EXP_1_3.split_factor_last/EXP_1_3.split_factor_first as relative_split_factor,
            case when NAD_3.latest_split_date is null then 0 else NAD_3.latest_split_date end as latest_split_date,
case when (EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100-floor((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)<.5 then floor((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)/100 else ceiling((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)/100 end as new_strike,
            floor((case when (EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100-floor((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)<.5 then floor((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)/100 else ceiling((EXP_1_3.strike/(EXP_1_3.split_factor_last/EXP_1_3.split_factor_first))*100)/100 end)*1000) as pre_code


            from

                (
                select

                kgb_3.effective_date,
                kgb_3.RIC,
                kgb_3.instrument_code,
                kgb_3.instrument_type,
                kgb_3.strike,
                kgb_3.price,
                kgb_3.volume,
                kgb_3.open_interest,
                kgb_3.net,
                kgb_3.bid,
                kgb_3.ask,
                kgb_3.implied_volatility,
                kgb_3.delta,
                kgb_3.gamma,
                kgb_3.expiration_date,
                case when kbr_3.cumulative_factor is null then 1 else kbr_3.cumulative_factor end as split_factor_first,
                kgb_3.split_factor_last

                from

                    (
                    select

                    ak_3.effective_date,
                    ak_3.RIC,
                    ak_3.instrument_code,
                    ak_3.instrument_type,
                    ak_3.strike,
                    ak_3.price,
                    ak_3.volume,
                    ak_3.open_interest,
                    ak_3.net,
                    ak_3.bid,
                    ak_3.ask,
                    ak_3.implied_volatility,
                    ak_3.delta,
                    ak_3.gamma,
                    ak_3.expiration_date,
                    case when mk_3.cumulative_factor is null then 1 else mk_3.cumulative_factor end as split_factor_last

                    from

                        (
                        select

                        effective_date,
                        RIC,
                        instrument_code,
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
                        expiration_date

                        from
                            options.master_cboe_options

                            where effective_date between lookup_date_1 and lookup_date_2

                            and instrument_code in

                            (
                            select instrument_code
                            from
                                options.instruments_list_temp_2
                            )

                        ) ak_3

                        left join

                        (
                        select

                        m_1_3.ric,
                        m_2_3.cumulative_factor

                        from

                            (
                            select

                            max(effective_date) as fecha_ultimo_factor,
                            ric

                            from
                                options.stocks_split_factor

                                where effective_date<=lookup_date_2

                                group by

                                ric

                            ) m_1_3

                            left join

                            (
                            select

                            effective_date,
                            ric,
                            cumulative_factor

                            from
                                options.stocks_split_factor

                            ) m_2_3

                            on m_1_3.fecha_ultimo_factor=m_2_3.effective_date
                            and m_1_3.ric=m_2_3.ric
                        ) mk_3

                        on ak_3.RIC=mk_3.RIC

                ) kgb_3


                left join


                (
                select

                effective_date,
                ric,
                cumulative_factor

                from
                    options.stocks_split_factor

                ) kbr_3

                on kgb_3.effective_date=kbr_3.effective_date
                and kgb_3.RIC=kbr_3.ric

            ) EXP_1_3


            left join

            (
            select

            ric,
            max(effective_date) as latest_split_date

            from
                options.master_stock_splits

                where effective_date between lookup_date_1 and lookup_date_2

                group by ric
            ) NAD_3

            on EXP_1_3.RIC=NAD_3.ric
        ) kr_3
    ) cd_3
    ) www

    on rrr.fecha_id=www.effective_date
    and rrr.ric=www.ric
    and rrr.instrument_code=www.instrument_code
    and rrr.instrument_code_split=www.instrument_code_split
) aaa

right join

options.instrument_analysis_01t bbb

on aaa.effective_date=bbb.effective_date
and aaa.ric=bbb.ric

where aaa.effective_date is null
)
;

end
