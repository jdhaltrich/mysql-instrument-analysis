use options;
delimiter //

create procedure instrument_analysis_01
(
in lookup_date_1 int,
in lookup_date_2 int
)
begin

drop table if exists options.instrument_analysis_01t;

create table options.instrument_analysis_01t
(
effective_date int(9) not null,
ric varchar(255) not null,
isin varchar(255) null,
precio_apertura decimal(25,10) null,
precio_maximo decimal(25,10) null,
precio_minimo decimal(25,10) null,
precio_cierre decimal(25,10) null,
acciones_circulacion bigint(20) null,
volumen_negociado bigint(20) null,
flag_no_price tinyint null,

primary key (effective_date, ric)
);

insert into options.instrument_analysis_01t

(
select

p.fecha_id as effective_date,
ric,
isin,
precio_apertura,
precio_maximo,
precio_minimo,
precio_cierre,
acciones_circulacion,
volumen_negociado,
case when q.precio_cierre is null then 1 else 0 end as flag_no_price

from

    (
    select

    fecha_id

    from

        options.master_operaciones

        where
        fecha_id between lookup_date_1 and lookup_date_2 and nasdaq=1
    ) p

    left join

    (
    select
    fecha_precio,
    ric,
    isin,
    precio_apertura,
    precio_maximo,
    precio_minimo,
    precio_cierre,
    acciones_circulacion,
    volumen_negociado

    from
        options.nasdaq

    union all

    select
    fecha_precio,
    ric,
    isin,
    precio_apertura,
    precio_maximo,
    precio_minimo,
    precio_cierre,
    acciones_circulacion,
    volumen_negociado

    from
        options.nyse
    ) q

    on p.fecha_id=q.fecha_precio

    where q.ric in 

    (
    select
    ric

    from
        options.instruments_list_temp_2_02
    )

)
;

end
