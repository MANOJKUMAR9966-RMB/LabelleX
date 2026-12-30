from datetime import datetime, timedelta
import hashlib
import math
from typing import Any, Dict, Optional
import uuid


class EvidenceVault:

    @staticmethod
    def generate_sha256_hash(image_bytes: bytes) -> str:
        """Creates an immutable cryptographic digest under Section 65B Indian Evidence Act."""
        hasher = hashlib.sha256()
        hasher.update(image_bytes)
        return hasher.hexdigest()

    @staticmethod
    def haversine_distance_meters(
        lat1: float, lon1: float, lat2: float, lon2: float
    ) -> float:
        """
        Calculates the great-circle distance between two GPS coordinates in meters.
        Used to enforce the 50-meter field inspector geofence.
        """
        r = 6371000.0  # Earth's radius in meters

        phi1 = math.radians(lat1)
        phi2 = math.radians(lat2)
        delta_phi = math.radians(lat2 - lat1)
        delta_lambda = math.radians(lon2 - lon1)

        a = (
            math.sin(delta_phi / 2.0) ** 2
            + math.cos(phi1) * math.cos(phi2) * math.sin(delta_lambda / 2.0) ** 2
        )
        c = 2 * math.atan2(math.sqrt(a), math.sqrt(1.0 - a))

        return round(r * c, 2)

    @classmethod
    def verify_officer_geofence(
        cls,
        shop_lat: float,
        shop_lon: float,
        officer_lat: float,
        officer_lon: float,
        allowed_radius_meters: float = 50.0,
    ) -> Dict[str, Any]:
        """
        Anti-Corruption Lock: An officer cannot resolve or dismiss a complaint
        from home or a desk. The checklist unlocks strictly within 50 meters.
        """
        dist = cls.haversine_distance_meters(
            shop_lat, shop_lon, officer_lat, officer_lon
        )
        is_unlocked = dist <= allowed_radius_meters

        return {
            "distance_meters": dist,
            "threshold_meters": allowed_radius_meters,
            "geofence_unlocked": is_unlocked,
            "status": (
                "OFFICER_ON_SITE" if is_unlocked else "GEOFENCE_LOCKED"
            ),
        }

    @staticmethod
    def check_sla_breach(
        created_at: datetime, sla_hours: int = 24
    ) -> Dict[str, Any]:
        """
        Escalation Engine: If an assigned officer fails to inspect within 24 hours,
        the case escalates to District Vigilance.
        """
        now = datetime.utcnow()
        deadline = created_at + timedelta(hours=sla_hours)
        is_breached = now > deadline

        return {
            "created_at": created_at.isoformat(),
            "deadline": deadline.isoformat(),
            "is_breached": is_breached,
            "action": (
                "AUTO_ESCALATE_TO_SUPERINTENDENT"
                if is_breached
                else "WITHIN_SLA"
            ),
        }