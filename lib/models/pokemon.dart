class Pokemon {
  final String name;
  final List<String> abilities;
  final String imageURL;
  final int height;
  final int weight;
  final List<String> sprites;

  Pokemon({
    required this.name,
    required this.abilities,
    required this.imageURL,
    required this.height,
    required this.weight,
    required this.sprites,
  });

  factory Pokemon.fromJSON(Map<String, dynamic> json) {
    List<String> spritesList = [];

    final abilitiesList = (json['abilities'] as List)
        .map((item) => item['ability']['name'] as String)
        .toList();

    final image = json['sprites']['other']['dream_world']['front_default'];
    final name = json['name'];
    final height = json['height'];
    final weight = json['weight'];

    json['sprites'].forEach((key, value) {
      if (value is String) {
        spritesList.add(value);
      }
    });

    json['sprites']['other'].forEach((key, value1) {
      if (value1 is Map<String, dynamic>) {
        value1.forEach((key, value2) {
          if (value2 is String) {
            spritesList.add(value2);
          }
        });
      }
    });

    return Pokemon(
      name: name,
      abilities: abilitiesList,
      imageURL: image,
      height: height,
      weight: weight,
      sprites: spritesList,
    );
  }
}


/* 

{
  'name': 'charmander'
  'abilities' : [
    {
      'ability': {
        'name': 'fire',
        'url': '...'
      }
      ...
    },
    {...},
  ],
  'sprites' : {
    ...
    'other':
      'dream_world': {
        'front_default': 'url'
      }
  }

},

*/