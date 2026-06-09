CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY ,
    customer_name VARCHAR(100) NOT NULL ,
    credit_limit NUMERIC(10, 2) NOT NULL
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY ,
    customer_id INT REFERENCES customers(customer_id),
    order_amount NUMERIC(10, 2) NOT NULL
);

CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
DECLARE
    v_credit_limit NUMERIC(10, 2);
BEGIN
    SELECT c.credit_limit INTO v_credit_limit
    FROM customers c
    WHERE c.customer_id = NEW.customer_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Khong tim thay khach hang';
    end if;

    IF v_credit_limit < NEW.order_amount THEN
        RAISE EXCEPTION 'Khong du so tien du de giao dich';
    end if;
    RETURN NEW;
end;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER trg_check_credit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (customer_name, credit_limit) VALUES
    ('Nguyen Van A', 1000000),
    ('Tran Thi B', 2000000),
    ('Le Van C', 500000);

INSERT INTO orders (customer_id, order_amount)
VALUES (1, 400000);


INSERT INTO orders (customer_id, order_amount)
VALUES (2, 3000000);




