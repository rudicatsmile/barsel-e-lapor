<?php
// Database connection class
class Database
{
    private $host;
    private $db_name;
    private $username;
    private $password;
    private $port;
    private $conn;

    public function __construct()
    {
        $this->host = 'localhost';
        $this->db_name = 'bb_perbendaharaan_digiped';
        $this->username = 'root';
        $this->password = '';
        $this->port = '3306';
    }

    public function connect()
    {
        $this->conn = null;

        try {
            $dsn = "mysql:host=" . $this->host . ";port=" . $this->port . ";dbname=" . $this->db_name . ";charset=utf8mb4";
            // error_log("Connecting to database: " . $dsn . " with user: " . $this->username);

            $this->conn = new PDO(
                $dsn,
                $this->username,
                $this->password
            );
            $this->conn->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
            $this->conn->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
            $this->conn->setAttribute(PDO::ATTR_EMULATE_PREPARES, false);
        } catch (PDOException $exception) {
            sendJsonResponse([
                'success' => false,
                'message' => 'Database connection failed',
                'error' => $exception->getMessage()
            ], 500);
        }

        return $this->conn;
    }

    public function disconnect()
    {
        $this->conn = null;
    }

    public function getConnection()
    {
        if ($this->conn === null) {
            $this->connect();
        }
        return $this->conn;
    }
}
?>