import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pokemon.dart';

class ServicePokemon {
  Future<Pokemon> fetchPokemon(String name) async {
    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/${name.toLowerCase()}');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return Pokemon.fromJSON(data);
    } else {
      throw Exception("Error al cargar el puchamon");
    }
  }
}
