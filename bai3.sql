USE rikkeiclinicdb1;

DELIMITER //

CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    SELECT stock INTO v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    SELECT price INTO v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    START TRANSACTION;

    IF v_stock < p_quantity THEN
        ROLLBACK;
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Lỗi: Số lượng tồn kho không đủ';
        SET p_message = 'Lỗi: Số lượng tồn kho không đủ';
    ELSE
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        UPDATE Patient_Invoices
        SET total_due = total_due + (v_price * p_quantity),
            last_updated = CURRENT_TIMESTAMP
        WHERE patient_id = p_patient_id;

        COMMIT;
        SET p_message = 'Đã cấp phát thành công';
    END IF;
END //

DELIMITER ;
DROP PROCEDURE DispenseMedicine;
CALL DispenseMedicine(1,1,1,@msg);
SELECT @msg