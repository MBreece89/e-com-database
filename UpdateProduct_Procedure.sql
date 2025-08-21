DELIMITER //
CREATE PROCEDURE UpdateProductStock(
    IN p_product_id INT,
    IN p_quantity_change INT,
    IN p_change_type ENUM('restock', 'sale', 'adjustment', 'return'),
    IN p_notes TEXT
)
BEGIN
    DECLARE current_stock INT;
    DECLARE new_stock INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;
    
    START TRANSACTION;
    
    -- Get current stock
    SELECT stock_quantity INTO current_stock 
    FROM products 
    WHERE product_id = p_product_id;
    
    -- Calculate new stock
    SET new_stock = current_stock + p_quantity_change;
    
    -- Check if new stock would be negative
    IF new_stock < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock quantity';
    END IF;
    
    -- Update product stock
    UPDATE products 
    SET stock_quantity = new_stock, 
        updated_at = CURRENT_TIMESTAMP
    WHERE product_id = p_product_id;
    
    -- Log the inventory change
    INSERT INTO inventory_log (product_id, change_type, quantity_change, previous_quantity, new_quantity, notes)
    VALUES (p_product_id, p_change_type, p_quantity_change, current_stock, new_stock, p_notes);
    
    COMMIT;
END //
DELIMITER ;