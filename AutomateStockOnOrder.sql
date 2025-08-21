DELIMITER //
CREATE TRIGGER update_stock_after_order
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    CALL UpdateProductStock(NEW.product_id, -NEW.quantity, 'sale', CONCAT('Order ID: ', NEW.order_id));
END //
DELIMITER ;