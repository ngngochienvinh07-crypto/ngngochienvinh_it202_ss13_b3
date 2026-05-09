create table price_change_logs (
    log_id int primary key auto_increment,
    medicine_code varchar(50) not null,
    old_price decimal(18,2) not null,
    new_price decimal(18,2) not null,
    status varchar(50),
    price_difference decimal(18,2),
    created_at datetime default current_timestamp
);

delimiter //

create trigger before_medicines_update
before update on medicines
for each row
begin
    -- kiểm tra giá thuốc mới có hợp lệ hay không
    if new.unitprice <= 0 then
        signal sqlstate '45000'
        set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
    end if;

    -- ghi log nếu giá thuốc thay đổi
    if new.unitprice <> old.unitprice then
        insert into price_change_logs (
            medicine_code,
            old_price,
            new_price,
            status,
            price_difference
        )
        values (
            old.medicinecode,
            old.unitprice,
            new.unitprice,
            case
                when new.unitprice > old.unitprice then 'PRICE INCREASE'
                else 'PRICE DECREASE'
            end,
            abs(new.unitprice - old.unitprice)
        );
    end if;
end //

delimiter ;

update medicines
set unitprice = 150.00
where medicinecode = 'MED001';

select * from price_change_logs;

update medicines
set unitprice = 80.00
where medicinecode = 'MED001';

update medicines
set stockquantity = 100
where medicinecode = 'MED001';

update medicines
set unitprice = -5000
where medicinecode = 'MED001';