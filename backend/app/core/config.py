"""
Central application settings.
All configuration is read from environment variables (see .env.example).
Never hardcode secrets or connection strings anywhere else in the codebase.
"""

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    # --- App ---
    APP_NAME: str = "VenomScope API"
    ENVIRONMENT: str = "development"
    DEBUG: bool = True

    # --- Database ---
    DATABASE_URL: str

    # --- CORS ---
    ALLOWED_ORIGINS: str = "http://localhost:5173"

    # --- External APIs (base URLs, no keys needed for these) ---
    UNIPROT_BASE_URL: str = "https://rest.uniprot.org"
    RCSB_BASE_URL: str = "https://data.rcsb.org/rest/v1"
    ALPHAFOLD_BASE_URL: str = "https://alphafold.ebi.ac.uk/api"

    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    @property
    def cors_origins(self) -> list[str]:
        return [origin.strip() for origin in self.ALLOWED_ORIGINS.split(",")]


settings = Settings()
