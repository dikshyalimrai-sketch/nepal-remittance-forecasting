-- Runs once, the first time the MySQL volume is created.
CREATE TABLE IF NOT EXISTS monthly_data (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  date DATE NOT NULL UNIQUE,
  fiscal_year VARCHAR(7) NOT NULL,
  month_name VARCHAR(9) NOT NULL,
  remittance_npr_million DECIMAL(12,1) NOT NULL,
  usd_npr_rate_nrb DECIMAL(10,4) NULL,
  forex_reserves_usd_million DECIMAL(10,1) NULL,
  new_workers INT NULL,
  renew_workers INT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS forecasts (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  model_name VARCHAR(50) NOT NULL,
  uses_indicators TINYINT(1) NOT NULL DEFAULT 0,
  forecast_date DATE NOT NULL,
  predicted_npr_million DECIMAL(12,1) NOT NULL,
  lower_npr_million DECIMAL(12,1) NULL,
  upper_npr_million DECIMAL(12,1) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS model_metrics (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  model_name VARCHAR(50) NOT NULL,
  uses_indicators TINYINT(1) NOT NULL DEFAULT 0,
  mae DECIMAL(14,2) NULL,
  rmse DECIMAL(14,2) NULL,
  mape DECIMAL(8,3) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
