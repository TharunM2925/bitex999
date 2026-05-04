"""
Menu service: browse menu items by restaurant, group by category.
"""

import uuid
from collections import defaultdict

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.exceptions import RestaurantNotFoundError
from app.models.menu import MenuItem
from app.models.restaurant import Restaurant
from app.schemas.menu import MenuCategoryResponse, MenuItemResponse


class MenuService:
    def __init__(self, db: AsyncSession) -> None:
        self._db = db

    async def get_menu(
        self,
        restaurant_id: uuid.UUID,
        category: str | None = None,
        is_veg: bool | None = None,
    ) -> list[MenuCategoryResponse]:
        """Get menu items grouped by category for a restaurant."""
        # Verify restaurant exists
        rest_result = await self._db.execute(
            select(Restaurant.id).where(Restaurant.id == restaurant_id)
        )
        if rest_result.scalar_one_or_none() is None:
            raise RestaurantNotFoundError()

        query = (
            select(MenuItem)
            .where(MenuItem.restaurant_id == restaurant_id)
            .where(MenuItem.is_available.is_(True))
            .order_by(MenuItem.sort_order.asc(), MenuItem.name.asc())
        )

        if category:
            query = query.where(MenuItem.category == category)
        if is_veg is not None:
            query = query.where(MenuItem.is_veg == is_veg)

        result = await self._db.execute(query)
        items = result.scalars().all()

        # Group by category
        grouped: dict[str, list[MenuItemResponse]] = defaultdict(list)
        for item in items:
            grouped[item.category].append(MenuItemResponse.model_validate(item))

        return [
            MenuCategoryResponse(category=cat, items=cat_items)
            for cat, cat_items in grouped.items()
        ]

    async def get_menu_item(self, item_id: uuid.UUID) -> MenuItemResponse:
        result = await self._db.execute(
            select(MenuItem).where(MenuItem.id == item_id)
        )
        item = result.scalar_one_or_none()
        if item is None:
            from app.exceptions import MenuItemNotFoundError
            raise MenuItemNotFoundError()
        return MenuItemResponse.model_validate(item)
