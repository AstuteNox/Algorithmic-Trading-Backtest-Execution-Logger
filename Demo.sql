CREATE TABLE assets (
asset_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
ticker VARCHAR(20) NOT NULL UNIQUE,
asset_name VARCHAR(100) NOT NULL,
asset_class varchar(30) NOT NULL
);

CREATE TABLE strategies (
strategy_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
strategy_name VARCHAR(50) NOT NULL UNIQUE,
description TEXT,
model_type VARCHAR(50) NOT NULL,
created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE backtest_runs (
run_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
strategy_id INT NOT NULL REFERENCES strategies(strategy_id) ON DELETE CASCADE,
start_date DATE NOT NULL CHECK (end_date >= start_date),
end_date DATE NOT NULL CHECK (end_date >= start_date),
initial_capital NUMERIC(14, 2) NOT NULL CHECK (initial_capital > 0),
hyperparameters JSONB NOT NULL DEFAULT '{}'::jsonb,
executed_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE trades (
trade_id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
run_id INT NOT NULL REFERENCES backtest_runs(run_id) ON DELETE CASCADE,
asset_id INT NOT NULL REFERENCES assets(asset_id),
side VARCHAR(4) NOT NULL CHECK (side IN ('BUY', 'SELL')),
quantity NUMERIC(16, 6) NOT NULL CHECK (quantity > 0),
execution_price NUMERIC(14, 4) NOT NULL CHECK (execution_price > 0),
fee NUMERIC(10, 4) NOT NULL CHECK (fee >= 0),
executed_at TIMESTAMPTZ NOT NULL
);

INSERT INTO assets (ticker, asset_name, asset_class)
VALUES
('BTC-USD', 'Bitcoin', 'CRYPTO'),
('AAPL', 'Apple Inc.', 'EQUITY'),
('SPY', 'SPDR S&P 500 ETF', 'ETF')
RETURNING *;

INSERT INTO strategies (strategy_name, description, model_type)
VALUES
('SMA_CROSSOVER', '50/200-day simple moving average crossover baseline', 'RULE_BASED'),
('XGB_ALPHA_1', 'Gradient boosted tree predicting 4-hour return direction', 'XGBOOST')
RETURNING *;

INSERT INTO backtest_runs (strategy_id, start_date, end_date, initial_capital, hyperparameters)
VALUES
(1, '2026-01-01', '2026-06-30', 10000.00, '{"fast_window": 50, "slow_window": 200}'::jsonb),
(2, '2026-01-01', '2026-06-30', 10000.00, '{"n_estimators": 100, "max_depth": 4, "learning_rate": 0.05}'::jsonb),
(2, '2026-01-01', '2026-06-30', 10000.00, '{"n_estimators": 500, "max_depth": 4, "learning_rate": 0.05}'::jsonb)
RETURNING *;

INSERT INTO trades (run_id, asset_id, side, quantity, execution_price, fee, executed_at)
VALUES
(1, 2, 'BUY', 20, 180.00, 1.00, '2026-02-01 10:00:00+00'),
(1, 2, 'SELL', 20, 192.00, 1.00, '2026-03-01 12:30:00+00'),
(2, 1, 'BUY', 0.10, 60000.00, 12.50, '2026-04-01 1:32:00+00'),
(2, 1, 'SELL', 0.10, 68500.00, 12.50, '2026-04-25 5:23:00+00'),
(2, 3, 'BUY', 5, 728.32, 25.00, '2026-04-26 12:00:00+00'),
(2, 3, 'SELL', 5, 729.00, 25.00, '2026-04-30 4:00:00+00'),
(1, 3, 'BUY', 26, 728.32, 9.45, '2026-05-02 9:00:00+00'),
(1, 3, 'SELL', 26, 734.00, 9.45, '2026-05-10 1:00:00+00'),
(3, 1, 'BUY', 50, 59672.14, 0.35, '2026-06-10 5:00:00+00'),
(3, 1, 'SELL', 50, 60000.00, 0.35, '2026-06-28 14:43:00+00')
RETURNING *;
