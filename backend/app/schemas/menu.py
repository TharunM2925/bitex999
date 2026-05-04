"""
Pydantic schemas for menu browsing.
"""

import uuid
from datetime import datetime

from pydantic import BaseModel


class MenuItemResponse(BaseModel):
    id: uuid.UUID
    restaurant_id: uuid.UUID
    name: str
    description: str | None
    image_url: str | None
    price: float
    category: str
    is_veg: bool
    is_available: bool
    is_bestseller: bool
    spice_level: int
    preparation_time_min: int
    sort_order: int

    model_config = {"from_attributes": True}


class MenuCategoryResponse(BaseModel):
    """Menu items grouped by category."""
    category: str
    items: list[MenuItemResponse]
