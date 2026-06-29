import 'package:flutter/material.dart';
import '../models/clima_model.dart';
import '../repository/clima_repository.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final cidadeController = TextEditingController();
  final estadoController = TextEditingController();
  final ClimaRepository repository = ClimaRepository();

  ClimaModel? clima;
  bool carregando = false;
@override
void initState() {
  super.initState();
  carregarUltimaLocalizacao();
}

Future<void> carregarUltimaLocalizacao() async {
  try {
    setState(() {
      carregando = true;
    });

    final resultado =
        await repository.buscarUltimaLocalizacaoSalva();

    setState(() {
      clima = resultado;
      carregando = false;
    });
  } catch (e) {
    setState(() {
      carregando = false;
    });
  }
}

  Future<void> buscarClima() async {
    try {
      setState(() {
        carregando = true;
      });

      final resultado = await repository.buscarClimaPorCidade(
        cidadeController.text,
        estadoController.text,
      );

      setState(() {
        clima = resultado;
        carregando = false;
      });
    } catch (e) {
      setState(() {
        carregando = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro: $e'),
        ),
      );
    }
  }

  @override
  void dispose() {
    cidadeController.dispose();
    estadoController.dispose();
    super.dispose();
  }

  Widget cardInfo(String titulo, String valor) {
    return Card(
      child: ListTile(
        title: Text(titulo),
        subtitle: Text(
          valor,
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffeef5ff),
      appBar: AppBar(
        title: const Text('Meu Clima'),
        centerTitle: true,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: cidadeController,
              decoration: const InputDecoration(
                labelText: 'Digite uma cidade',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.location_city),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: estadoController,
              decoration: const InputDecoration(
                labelText: 'Digite o estado',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.map),
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: carregando ? null : buscarClima,
                icon: const Icon(Icons.search),
                label: const Text('Buscar previsão'),
              ),
            ),

            const SizedBox(height: 20),

            if (carregando) const CircularProgressIndicator(),

            if (clima != null && !carregando)
              Expanded(
                child: ListView(
                  children: [
                    Text(
                      clima!.cidade,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 16),

                    cardInfo('Temperatura atual', '${clima!.temperatura} °C'),
                    cardInfo('Umidade do ar', '${clima!.umidade} %'),
                    cardInfo('Velocidade do vento', '${clima!.vento} km/h'),
                    cardInfo('Máxima do dia', '${clima!.maxima} °C'),
                    cardInfo('Mínima do dia', '${clima!.minima} °C'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}