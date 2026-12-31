import unittest

import gen_stations


def station(id, provider="yerevan_gis", lat=40.1, lon=44.5):
    return {"id": id, "provider": provider, "latitude": lat, "longitude": lon}


class BuildListTest(unittest.TestCase):
    def test_flattens_in_id_order(self):
        result = gen_stations.build_list([station(7, lat=1.5, lon=2.5), station(3)])
        self.assertEqual(result, [3, 40.1, 44.5, 7, 1.5, 2.5])

    def test_drops_providers_without_aqi_and_missing_coordinates(self):
        result = gen_stations.build_list(
            [station(1, provider="open_meteo"), station(2, lat=None), station(3)]
        )
        self.assertEqual(result, [3, 40.1, 44.5])

    def test_request_identifies_the_script(self):
        agent = gen_stations.request().get_header("User-agent")
        self.assertTrue(agent.startswith("GarminAirQuality-station-list/"))


if __name__ == "__main__":
    unittest.main()
