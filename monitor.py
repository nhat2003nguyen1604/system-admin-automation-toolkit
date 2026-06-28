#!/usr/bin/env python3
"""
monitor.py - Lightweight system health monitor

Checks CPU, RAM, and disk usage against configurable thresholds.
Sends an alert through a webhook when a threshold is exceeded.
Designed to be run periodically via cron.

Usage:
    python3 monitor.py
    python3 monitor.py --config monitor_config.json
"""

import argparse
import json
import logging
import os
import sys
from json import JSONDecodeError
from typing import Any

try:
    import psutil
except ImportError:
    print("ERROR: psutil is required. Install it with: pip install -r requirements.txt")
    sys.exit(1)

try:
    import requests
except ImportError:
    requests = None  # Webhook alerts will be skipped if requests is not installed.


DEFAULT_CONFIG: dict[str, Any] = {
    "cpu_threshold_percent": 90,
    "ram_threshold_percent": 90,
    "disk_threshold_percent": 85,
    "disk_path": "/",
    "webhook_url": "",
    "log_file": "monitor.log",
}


def load_config(path: str) -> dict[str, Any]:
    """Load monitor settings from JSON and fall back to defaults."""
    config = DEFAULT_CONFIG.copy()

    if path and os.path.exists(path):
        try:
            with open(path, "r", encoding="utf-8") as file:
                user_config = json.load(file)
            config.update(user_config)
        except JSONDecodeError as error:
            print(f"ERROR: Invalid JSON config file '{path}': {error}")
            sys.exit(1)

    validate_config(config)
    return config


def validate_config(config: dict[str, Any]) -> None:
    """Validate important config values before running checks."""
    threshold_keys = [
        "cpu_threshold_percent",
        "ram_threshold_percent",
        "disk_threshold_percent",
    ]

    for key in threshold_keys:
        value = config.get(key)
        if not isinstance(value, (int, float)) or not 0 <= value <= 100:
            print(f"ERROR: {key} must be a number between 0 and 100.")
            sys.exit(1)

    disk_path = config.get("disk_path", "/")
    if not os.path.exists(disk_path):
        print(f"ERROR: disk_path does not exist: {disk_path}")
        sys.exit(1)


def setup_logging(log_file: str) -> logging.Logger:
    """Configure logging to both a file and the console."""
    logger = logging.getLogger("monitor")
    logger.setLevel(logging.INFO)

    # Avoid duplicate log entries if setup_logging is called more than once.
    if logger.handlers:
        return logger

    log_dir = os.path.dirname(log_file)
    if log_dir:
        os.makedirs(log_dir, exist_ok=True)

    formatter = logging.Formatter("%(asctime)s | %(levelname)s | %(message)s")

    file_handler = logging.FileHandler(log_file)
    file_handler.setFormatter(formatter)
    logger.addHandler(file_handler)

    console_handler = logging.StreamHandler()
    console_handler.setFormatter(formatter)
    logger.addHandler(console_handler)

    return logger


def send_alert(message: str, webhook_url: str, logger: logging.Logger) -> None:
    """Send an alert to a webhook, such as Discord or Slack."""
    logger.warning("ALERT: %s", message)

    if webhook_url and requests:
        try:
            response = requests.post(webhook_url, json={"content": message}, timeout=5)
            response.raise_for_status()
        except Exception as error:
            logger.error("Failed to send webhook alert: %s", error)
    elif webhook_url and not requests:
        logger.error("requests library is not installed; cannot send webhook alert.")


def check_cpu(config: dict[str, Any], logger: logging.Logger) -> None:
    usage = psutil.cpu_percent(interval=1)
    logger.info("CPU usage: %s%%", usage)

    if usage >= config["cpu_threshold_percent"]:
        send_alert(
            f"⚠️ High CPU usage: {usage}% (threshold: {config['cpu_threshold_percent']}%)",
            config["webhook_url"],
            logger,
        )


def check_ram(config: dict[str, Any], logger: logging.Logger) -> None:
    memory = psutil.virtual_memory()
    logger.info("RAM usage: %s%%", memory.percent)

    if memory.percent >= config["ram_threshold_percent"]:
        send_alert(
            f"⚠️ High RAM usage: {memory.percent}% (threshold: {config['ram_threshold_percent']}%)",
            config["webhook_url"],
            logger,
        )


def check_disk(config: dict[str, Any], logger: logging.Logger) -> None:
    disk = psutil.disk_usage(config["disk_path"])
    logger.info("Disk usage (%s): %s%%", config["disk_path"], disk.percent)

    if disk.percent >= config["disk_threshold_percent"]:
        send_alert(
            f"⚠️ High disk usage on {config['disk_path']}: {disk.percent}% "
            f"(threshold: {config['disk_threshold_percent']}%)",
            config["webhook_url"],
            logger,
        )


def main() -> None:
    parser = argparse.ArgumentParser(description="Lightweight system health monitor")
    parser.add_argument(
        "--config",
        default="monitor_config.json",
        help="Path to the JSON config file. Defaults to monitor_config.json.",
    )
    args = parser.parse_args()

    config = load_config(args.config)
    logger = setup_logging(config["log_file"])

    logger.info("=== Monitor run started ===")
    check_cpu(config, logger)
    check_ram(config, logger)
    check_disk(config, logger)
    logger.info("=== Monitor run finished ===")


if __name__ == "__main__":
    main()
