-- xóa thủ tục cũ
drop procedure if exists PayHospitalFee;

-- viết lại thủ tục mới bằng transaction cơ bản
DELIMITER //

create procedure PayHospitalFee(
	in p_patient_id int, 
    in p_amount decimal(18,2)
)
begin
    -- 1. bắt đầu giao dịch
    -- lệnh này tạo ra một "vùng đệm", mọi thay đổi bên dưới sẽ không lưu ngay
    start transaction;

    -- 2. thực hiện bước 1: trừ tiền trong ví
    update wallets 
    set balance = balance - p_amount 
    where patient_id = p_patient_id;

    -- 3. thực hiện bước 2: giảm trừ công nợ
    update patient_invoices 
    set total_due = total_due - p_amount 
    where patient_id = p_patient_id;

    -- 4. kiểm tra logic (ví dụ: không cho phép nợ âm hoặc ví âm sau khi thanh toán)
    -- nếu mọi thứ hợp lệ, ta mới chốt dữ liệu
    if p_amount > 0 then
        -- xác nhận và lưu vĩnh viễn các thay đổi vào database
        commit;
    else
        -- nếu có gì đó sai sai (ví dụ số tiền âm), ta hủy bỏ toàn bộ
        rollback;
    end if;

end //

DELIMITER ;