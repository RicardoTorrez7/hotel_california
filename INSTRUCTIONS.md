# Hotel California Application

## Instructions to run the application

### 1. Database Setup

1.  Make sure you have MySQL installed and running on your machine.
2.  Create a new database named `hotel_db`.
3.  Execute the `database.sql` file to create the tables. You can use the following command in your terminal:
    ```bash
    mysql -u your_mysql_user -p hotel_db < database.sql
    ```
    Replace `your_mysql_user` with your MySQL username. You will be prompted to enter your password.
4.  (Optional) Execute the `seeds.sql` file to insert two test users (an admin and an operator).
    ```bash
    mysql -u your_mysql_user -p hotel_db < seeds.sql
    ```
    **Important:** The `seeds.sql` file contains placeholder password hashes. You need to replace them with real bcrypt hashes for the passwords 'adminpass' and 'operatorpass'. You can use an online bcrypt generator or a script to create the hashes.

### 2. Application Setup

1.  Make sure you have Node.js and npm installed on your machine.
2.  Open a terminal in the root of the project (`hotel_california` directory).
3.  Install the dependencies using the following command:
    ```bash
    npm install
    ```
4.  Create a `.env` file in the root of the project and add the following environment variables:
    ```
    DB_HOST=localhost
    DB_USER=your_mysql_user
    DB_PASSWORD=your_mysql_password
    DB_NAME=hotel_db
    PORT=3000
    ```
    Replace `your_mysql_user` and `your_mysql_password` with your MySQL credentials.

### 3. Running the application

1.  Once the database and the application are set up, you can start the application using the following command:
    ```bash
    npm start
    ```
2.  The application will be running on `http://localhost:3000`.

### 4. Test Users

If you executed the `seeds.sql` file, you can use the following credentials to log in:

*   **Admin:**
    *   Username: `admin`
    *   Password: `adminpass`
*   **Operator:**
    *   Username: `operator`
    *   Password: `operatorpass`
