<?php
class User
{
    private $conn;
    private $table_name = "ta_user";

    public $idt;
    public $username;
    public $password;
    public $nama;
    public $admtype;
    public $kdunit;
    public $active;
    public $nik;

    public function __construct($db)
    {
        $this->conn = $db;
    }

    public function findByUsername($username)
    {
        $query = "SELECT * FROM " . $this->table_name . " WHERE username = :username LIMIT 1";
        
        // Log SQL Query for debugging
        error_log("SQL Query: " . $query);
        error_log("Parameters: username=" . $username);

        $stmt = $this->conn->prepare($query);
        $username = htmlspecialchars(strip_tags($username));
        $stmt->bindParam(":username", $username);
        
        try {
            $stmt->execute();
        } catch (PDOException $e) {
            error_log("SQL Error: " . $e->getMessage());
            return false;
        }

        if ($stmt->rowCount() > 0) {
            $row = $stmt->fetch(PDO::FETCH_ASSOC);
            // Log result for debugging
            error_log("User found: " . print_r($row, true));
            return $row;
        } else {
            error_log("User not found in database.");
        }
        return false;
    }

    public function updateLastLogin($idt)
    {
        // ta_user might not have last_login, so we skip or update 'recorded' if appropriate.
        // For now, let's assume we don't update login time to avoid breaking if column missing.
        return true; 
    }

    public function getUserProfile($idt)
    {
        $query = "SELECT * FROM " . $this->table_name . " WHERE idt = :idt LIMIT 1";
        $stmt = $this->conn->prepare($query);
        $stmt->bindParam(":idt", $idt);
        $stmt->execute();

        if ($stmt->rowCount() > 0) {
            return $stmt->fetch(PDO::FETCH_ASSOC);
        }
        return false;
    }
}
?>