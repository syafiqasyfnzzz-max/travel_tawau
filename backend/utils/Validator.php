<?php
/**
 * Validator Class
 * Handles input validation
 */

class Validator
{

    private $errors = [];

    /**
     * Validate required field
     * @param array $data
     * @param string $field
     * @param string $label
     */
    public function required($data, $field, $label = null)
    {
        $label = $label ?? $field;

        if (!isset($data[$field]) || trim($data[$field]) === '') {
            $this->errors[$field] = ucfirst($label) . ' is required';
        }
    }

    /**
     * Validate email format
     * @param array $data
     * @param string $field
     */
    public function email($data, $field)
    {
        if (isset($data[$field]) && !filter_var($data[$field], FILTER_VALIDATE_EMAIL)) {
            $this->errors[$field] = 'Invalid email format';
        }
    }

    /**
     * Validate minimum length
     * @param array $data
     * @param string $field
     * @param int $min
     * @param string $label
     */
    public function min($data, $field, $min, $label = null)
    {
        $label = $label ?? $field;

        if (isset($data[$field]) && strlen($data[$field]) < $min) {
            $this->errors[$field] = ucfirst($label) . " must be at least {$min} characters";
        }
    }

    /**
     * Validate maximum length
     * @param array $data
     * @param string $field
     * @param int $max
     * @param string $label
     */
    public function max($data, $field, $max, $label = null)
    {
        $label = $label ?? $field;

        if (isset($data[$field]) && strlen($data[$field]) > $max) {
            $this->errors[$field] = ucfirst($label) . " must not exceed {$max} characters";
        }
    }

    /**
     * Validate numeric value
     * @param array $data
     * @param string $field
     * @param string $label
     */
    public function numeric($data, $field, $label = null)
    {
        $label = $label ?? $field;

        if (isset($data[$field]) && !is_numeric($data[$field])) {
            $this->errors[$field] = ucfirst($label) . ' must be a number';
        }
    }

    /**
     * Validate value is in array
     * @param array $data
     * @param string $field
     * @param array $values
     * @param string $label
     */
    public function in($data, $field, $values, $label = null)
    {
        $label = $label ?? $field;

        if (isset($data[$field]) && !in_array($data[$field], $values)) {
            $this->errors[$field] = ucfirst($label) . ' must be one of: ' . implode(', ', $values);
        }
    }

    /**
     * Validate phone number
     * @param array $data
     * @param string $field
     */
    public function phone($data, $field)
    {
        if (isset($data[$field])) {
            $phone = preg_replace('/[^0-9+]/', '', $data[$field]);
            if (strlen($phone) < 10 || strlen($phone) > 15) {
                $this->errors[$field] = 'Invalid phone number format';
            }
        }
    }

    /**
     * Validate rating (1-5)
     * @param array $data
     * @param string $field
     */
    public function rating($data, $field)
    {
        if (isset($data[$field])) {
            $value = (int) $data[$field];
            if ($value < 1 || $value > 5) {
                $this->errors[$field] = 'Rating must be between 1 and 5';
            }
        }
    }

    /**
     * Validate date format
     * @param array $data
     * @param string $field
     * @param string $format
     */
    public function date($data, $field, $format = 'Y-m-d')
    {
        if (isset($data[$field])) {
            $d = DateTime::createFromFormat($format, $data[$field]);
            if (!$d || $d->format($format) !== $data[$field]) {
                $this->errors[$field] = "Invalid date format. Expected: {$format}";
            }
        }
    }

    /**
     * Check if validation passed
     * @return bool
     */
    public function passes()
    {
        return empty($this->errors);
    }

    /**
     * Check if validation failed
     * @return bool
     */
    public function fails()
    {
        return !$this->passes();
    }

    /**
     * Get validation errors
     * @return array
     */
    public function getErrors()
    {
        return $this->errors;
    }

    /**
     * Add custom error
     * @param string $field
     * @param string $message
     */
    public function addError($field, $message)
    {
        $this->errors[$field] = $message;
    }

    /**
     * Check for spam content
     * @param string $text
     * @return bool
     */
    public static function isSpam($text)
    {
        $text = strtolower($text);

        foreach (SPAM_KEYWORDS as $keyword) {
            if (strpos($text, strtolower($keyword)) !== false) {
                return true;
            }
        }

        return false;
    }
}

?>