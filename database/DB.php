<?php
/**
 * Database Connection Class
 * کلاس اتصال به بانک اطلاعات
 */

class Database {
    private $connection;
    private $host;
    private $user;
    private $password;
    private $database;
    private $charset;
    private static $instance = null;

    private function __construct() {
        $this->host = DB_HOST;
        $this->user = DB_USER;
        $this->password = DB_PASSWORD;
        $this->database = DB_NAME;
        $this->charset = DB_CHARSET;
        $this->connect();
    }

    /**
     * Singleton Pattern - دریافت یک نمونه از اتصال
     */
    public static function getInstance() {
        if (self::$instance === null) {
            self::$instance = new self();
        }
        return self::$instance;
    }

    /**
     * اتصال به بانک اطلاعات
     */
    private function connect() {
        try {
            $dsn = "mysql:host=" . $this->host . ";dbname=" . $this->database . ";charset=" . $this->charset . ";port=" . DB_PORT;
            
            $options = [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
                PDO::MYSQL_ATTR_INIT_COMMAND => "SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci"
            ];

            if (DB_PERSISTENT) {
                $options[PDO::ATTR_PERSISTENT] = true;
            }

            $this->connection = new PDO($dsn, $this->user, $this->password, $options);
            
            if (DEBUG_MODE) {
                log_message("Database connected successfully", "DEBUG");
            }
        } catch (PDOException $e) {
            log_message("Database connection failed: " . $e->getMessage(), "ERROR");
            die("خطا در اتصال به بانک اطلاعات: " . $e->getMessage());
        }
    }

    /**
     * دریافت اتصال
     */
    public function getConnection() {
        return $this->connection;
    }

    /**
     * اجرای کوئری معمولی
     */
    public function query($sql, $params = []) {
        try {
            $stmt = $this->connection->prepare($sql);
            $stmt->execute($params);
            return $stmt;
        } catch (PDOException $e) {
            log_message("Query error: " . $e->getMessage() . " | SQL: " . $sql, "ERROR");
            throw $e;
        }
    }

    /**
     * دریافت یک سطر
     */
    public function fetchOne($sql, $params = []) {
        $stmt = $this->query($sql, $params);
        return $stmt->fetch();
    }

    /**
     * دریافت تمامی سطرها
     */
    public function fetchAll($sql, $params = []) {
        $stmt = $this->query($sql, $params);
        return $stmt->fetchAll();
    }

    /**
     * درج یا به‌روزرسانی یا حذف
     */
    public function execute($sql, $params = []) {
        $stmt = $this->query($sql, $params);
        return $stmt->rowCount();
    }

    /**
     * دریافت ID آخرین درج
     */
    public function lastInsertId() {
        return $this->connection->lastInsertId();
    }

    /**
     * شروع تراکنش
     */
    public function beginTransaction() {
        return $this->connection->beginTransaction();
    }

    /**
     * تایید تراکنش
     */
    public function commit() {
        return $this->connection->commit();
    }

    /**
     * بازگرداندن تراکنش
     */
    public function rollback() {
        return $this->connection->rollback();
    }

    /**
     * بستن اتصال
     */
    public function close() {
        $this->connection = null;
    }
}

/**
 * لاگ گیری
 */
function log_message($message, $type = 'INFO') {
    if (!LOG_ERRORS) return;

    $timestamp = date('Y-m-d H:i:s');
    $log_file = LOG_PATH . date('Y-m-d') . '.log';
    $log_content = "[$timestamp] [$type] $message\n";

    error_log($log_content, 3, $log_file);

    if (DEBUG_MODE) {
        echo $log_content;
    }
}

?>
