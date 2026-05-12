DELIMITER //
CREATE PROCEDURE auto_payment(
	p_patient_id INT,
    p_total_payment DECIMAL(18,2)
)
BEGIN
	DECLARE v_balance DECIMAL(18,2);
    
    START TRANSACTION;
    
    IF p_total_payment < 0
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: so tien thanh toan phai lon hon 0';
	END IF;
    
    SELECT balance INTO v_balance
    FROM Wallets
    WHERE patient_id = p_patient_id;
    
    IF v_balance < p_total_payment
    THEN
		SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loi: So du khong du';
	END IF;
    
    UPDATE Wallets
    SET balance = balance - p_total_payment	
    WHERE patient_id = p_patient_id;
    
    UPDATE patient_invoices
    SET total_due = total_due - p_total_payment
    WHERE patient_id = p_patient_id;
    
    COMMIT;
    
    SELECT 'Thanh cong';
END
// DELIMITER ;

CALL auto_payment(1, 50000);

CALL auto_payment(1, 5000000);

CALL auto_payment(1, -50000);