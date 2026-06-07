import os
import sys
import logging
import subprocess
from pathlib import Path
from dotenv import load_dotenv


# =====================================================
# ENVIRONMENT
# =====================================================

load_dotenv()


# =====================================================
# PATHS
# =====================================================

BASE_DIR = Path(__file__).resolve().parent.parent

DBT_PROJECT_DIR = BASE_DIR / "dbt_medicare"

PYTHON_DIR = BASE_DIR / "python"

ENRICHMENT_SCRIPT = (
    PYTHON_DIR / "enrichment.py"
)


# =====================================================
# LOGGING
# =====================================================

logging.basicConfig(
    level=logging.INFO,
    format=(
        "%(asctime)s "
        "- %(levelname)s "
        "- %(message)s"
    )
)

logger = logging.getLogger(__name__)


# =====================================================
# COMMAND EXECUTOR
# =====================================================

def run_command(command, step_name):

    logger.info(
        f"Starting step: {step_name}"
    )

    try:

        result = subprocess.run(
            command,
            cwd=DBT_PROJECT_DIR,
            capture_output=True,
            text=True,
            check=True
        )

        logger.info(
            f"{step_name} completed successfully"
        )

        logger.info(result.stdout)

    except subprocess.CalledProcessError as e:

        logger.error(
            f"{step_name} failed"
        )

        logger.error(e.stderr)

        sys.exit(1)


# =====================================================
# DBT WORKFLOW
# =====================================================

def run_dbt_deps():

    run_command(
        ["dbt", "deps"],
        "Installing dbt packages"
    )


def run_dbt_build():

    run_command(
        ["dbt", "build"],
        "dbt model build"
    )


def run_dbt_snapshot():

    run_command(
        ["dbt", "snapshot"],
        "dbt SCD Type 2 snapshots"
    )


def run_dbt_tests():

    run_command(
        ["dbt", "test"],
        "dbt data quality tests"
    )


# =====================================================
# PYTHON ENRICHMENT
# =====================================================

def run_enrichment():

    logger.info(
        "Starting Python enrichment layer"
    )

    try:

        subprocess.run(
            [
                sys.executable,
                str(ENRICHMENT_SCRIPT)
            ],
            cwd=PYTHON_DIR,
            check=True
        )

        logger.info(
            "Python enrichment completed"
        )

    except subprocess.CalledProcessError:

        logger.exception(
            "Python enrichment failed"
        )

        sys.exit(1)


# =====================================================
# MAIN PIPELINE
# =====================================================

def run_pipeline():

    logger.info(
        "=" * 60
    )

    logger.info(
        "STARTING MEDICARE ANALYTICS PIPELINE"
    )

    logger.info(
        "=" * 60
    )

    # -----------------------------------
    # dbt dependencies
    # -----------------------------------

    run_dbt_deps()

    # -----------------------------------
    # Build models + tests
    # -----------------------------------

    run_dbt_build()

    # -----------------------------------
    # SCD Type 2 snapshots
    # -----------------------------------

    run_dbt_snapshot()

    # -----------------------------------
    # Explicit DQ tests
    # -----------------------------------

    run_dbt_tests()

    # -----------------------------------
    # Python analytics enrichment
    # -----------------------------------

    run_enrichment()

    logger.info(
        "=" * 60
    )

    logger.info(
        "PIPELINE EXECUTED SUCCESSFULLY"
    )

    logger.info(
        "=" * 60
    )


if __name__ == "__main__":
    run_pipeline()