import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gallery_app/models/pokemon.dart';
import 'package:gallery_app/services/service_pokemon.dart';
import 'package:http/http.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _tema = ThemeMode.dark;

  void cambiarTema(ThemeMode tema) {
    setState(() {
      _tema = tema;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      themeMode: _tema,
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.yellow),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.yellow,
          foregroundColor: Colors.black,
        ),
      ),

      darkTheme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple, brightness: Brightness.dark),
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.black,
        ),
      ),
      home: PokemonScreen(cambiarTema: cambiarTema),
      debugShowCheckedModeBanner: false,
    );
  }
}

class PokemonScreen extends StatefulWidget {
  final void Function(ThemeMode) cambiarTema;
  const PokemonScreen({super.key, required this.cambiarTema});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  final TextEditingController _controlador = TextEditingController();
  final ServicePokemon _pokeServicio = ServicePokemon();

  Future<Pokemon>? _pokemon;
  int indice = 0;

  void _buscarPokemon() {
    setState(() {
      _pokemon = _pokeServicio.fetchPokemon(_controlador.text);
      indice = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Galeria Pokemon')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              TextField(
                controller: _controlador,
                decoration: InputDecoration(
                  labelText: "Nombre del pokemon",
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 20),

              ElevatedButton(onPressed: _buscarPokemon, child: Text("Buscar pokemon")),

              SizedBox(height: 60),
              Text("Datos del pokemon"),
              SizedBox(height: 20),
              if (_pokemon == null)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text("Ingrese el nombre de un pokemon"),
                )
              else
                Column(
                  children: [
                    FutureBuilder<Pokemon>(
                      future: _pokemon,
                      builder: (context, datos) {
                        if (datos.connectionState == ConnectionState.waiting) {
                          return CircularProgressIndicator();
                        } else if (datos.hasError) {
                          if (datos.error is ClientException) {
                            return Text("Error de red. Revisa tu conexión a Internet");
                          }
                          return Text("Error al cargar el pokemon. ${datos.error}");
                        } else if (datos.hasData) {
                          final pokemon = datos.data!;
                          return Column(
                            children: [
                              SvgPicture.network(pokemon.imageURL),
                              SizedBox(height: 20),
                              Text(pokemon.name),
                              Text("Peso: ${pokemon.weight} kg"),
                              Text("Altura: ${pokemon.height} m"),
                              SizedBox(height: 10),
                              Wrap(
                                spacing: 5,
                                children: pokemon.abilities
                                    .map((ability) => Chip(label: Text(ability)))
                                    .toList(),
                              ),
                              // Text("Habilidades: ${pokemon.abilities.join(", ")}"),
                              SizedBox(height: 10),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      if (indice > 0) {
                                        setState(() {
                                          indice--;
                                        });
                                      }
                                    },
                                    child: Text("<"),
                                  ),
                                  Column(
                                    children: [
                                      pokemon.sprites[indice].contains(".svg")
                                          ? SvgPicture.network(
                                              pokemon.sprites[indice],
                                              width: 140,
                                              height: 140,
                                              fit: BoxFit.contain,
                                            )
                                          : Image.network(
                                              pokemon.sprites[indice],
                                              width: 140,
                                              height: 140,
                                              fit: BoxFit.contain,
                                            ),
                                      Text("${indice + 1} / ${pokemon.sprites.length}"),
                                    ],
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      if (indice < pokemon.sprites.length - 1) {
                                        setState(() {
                                          indice++;
                                        });
                                      }
                                    },
                                    child: Text(">"),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }
                        return Text("No se ha encontrado el pokemon");
                      },
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            tooltip: "Cambiar tema",
            onPressed: () => widget.cambiarTema(
              Theme.of(context).brightness == Brightness.dark
                  ? ThemeMode.light
                  : ThemeMode.dark,
            ),
            child: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
        ],
      ),
    );
  }
}
