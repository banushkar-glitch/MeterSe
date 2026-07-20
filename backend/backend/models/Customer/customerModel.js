const pool = require("../../config/db");

// Find customer
const findCustomerByPhone = async (phone) => {
  const result = await pool.query(
    "SELECT * FROM customers WHERE phone=$1",
    [phone]
  );
  return result.rows[0];
};

// Create customer 
const createCustomer = async (
  name,
  phone,
  email,
  password
) => {
  const result = await pool.query(
    `INSERT INTO customers
    (name, phone, email, password)
    VALUES ($1, $2, $3, $4)
    RETURNING *`,
    [name, phone, email, password]
  );

  return result.rows[0];
};

const updateCustomer = async (id, name, phone, email) => {
  const result = await pool.query(
    `UPDATE customers
     SET name=$1, phone=$2, email=$3
     WHERE id=$4
     RETURNING *`,
    [name, phone, email, id]
  );
  return result.rows[0];
};



module.exports = {
  findCustomerByPhone,
  createCustomer,
  updateCustomer,
};