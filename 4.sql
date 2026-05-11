create database E;
USE E;
DELIMITER //
CREATE PROCEDURE ProcessPayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18, 2),
    OUT p_status_message VARCHAR(255)
)
BEGIN
    DECLARE v_wallet_balance DECIMAL(18, 2);
    START TRANSACTION;
    IF p_amount <= 0 THEN
        SET p_status_message = 'Lỗi: Số tiền thanh toán phải lớn hơn 0';
        ROLLBACK;
    ELSE
        SELECT wallet_balance INTO v_wallet_balance 
        FROM Patients WHERE patient_id = p_patient_id;
        IF v_wallet_balance < p_amount THEN
            SET p_status_message = 'Lỗi: Số dư ví không đủ để thanh toán';
            ROLLBACK;
        ELSE
            UPDATE Patients 
            SET wallet_balance = wallet_balance - p_amount 
            WHERE patient_id = p_patient_id;

            UPDATE PatientDebts 
            SET total_debt = total_debt - p_amount 
            WHERE patient_id = p_patient_id;
            SET p_status_message = 'Thanh toán thành công';
            COMMIT;
        END IF;
    END IF;
END //
DELIMITER ;