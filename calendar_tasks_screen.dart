import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/tarefa.dart';
import 'auth_screen.dart';

class CalendarTasksScreen extends StatefulWidget {
  final String usuarioNome;

  const CalendarTasksScreen({
    super.key,
    required this.usuarioNome,
  });

  @override
  State<CalendarTasksScreen> createState() => _CalendarTasksScreenState();
}

class _CalendarTasksScreenState extends State<CalendarTasksScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();
  final List<Tarefa> _tarefas = [];

  DateTime _normalizarData(DateTime d) => DateTime(d.year, d.month, d.day);

  List<Tarefa> get _tarefasDoDiaOrdenadas {
    final diaAlvo = _normalizarData(_selectedDay);

    final doDia = _tarefas
        .where((t) => _normalizarData(t.data) == diaAlvo)
        .toList();

    doDia.sort((a, b) {
      if (a.concluida != b.concluida) {
        return a.concluida ? 1 : -1;
      }
      return a.titulo.toLowerCase().compareTo(b.titulo.toLowerCase());
    });

    return doDia;
  }

  Future<void> _abrirDialogAdicionarTarefa() async {
    final controller = TextEditingController();

    final tituloDigitado = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: const Color(0xFFFFFBEB),
          title: const Row(
            children: [
              Icon(Icons.add_task_rounded, color: Color(0xFFDB2777)),
              SizedBox(width: 8),
              Text(
                'Nova Tarefa',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1B4B),
                ),
              ),
            ],
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: 'Ex.: Revisar relatório diário',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFF5B21B6)),
              ),
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.of(context).pop(value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancelar',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isNotEmpty) {
                  Navigator.of(context).pop(controller.text.trim());
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF5B21B6),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Adicionar'),
            ),
          ],
        );
      },
    );

    if (tituloDigitado != null && tituloDigitado.isNotEmpty) {
      setState(() {
        _tarefas.add(
          Tarefa(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            titulo: tituloDigitado,
            data: _normalizarData(_selectedDay),
            concluida: false,
          ),
        );
      });
    }
  }

  void _alternarConclusao(Tarefa tarefa, bool? valor) {
    setState(() {
      tarefa.concluida = valor ?? false;
    });
  }

  void _removerTarefa(String id) {
    setState(() {
      _tarefas.removeWhere((t) => t.id == id);
    });
  }

  String _formatarDataCurta(DateTime d) {
    final dia = d.day.toString().padLeft(2, '0');
    final mes = d.month.toString().padLeft(2, '0');
    return '$dia/$mes/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final listaExibida = _tarefasDoDiaOrdenadas;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F3FF),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF5B21B6), Color(0xFFDB2777)],
            ),
          ),
        ),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Agenda & Tarefas',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'Olá, ${widget.usuarioNome}',
              style: const TextStyle(fontSize: 12, color: Color(0xFFFDE68A)),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _abrirDialogAdicionarTarefa,
        backgroundColor: const Color(0xFFDB2777),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text(
          'Nova Tarefa',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 10,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: TableCalendar<Tarefa>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2035, 12, 31),
              focusedDay: _focusedDay,
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              eventLoader: (day) {
                final alvo = _normalizarData(day);
                return _tarefas
                    .where((t) => _normalizarData(t.data) == alvo)
                    .toList();
              },
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
              },
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                  shape: BoxShape.circle,
                ),
                selectedDecoration: const BoxDecoration(
                  color: Color(0xFF5B21B6),
                  shape: BoxShape.circle,
                ),
                markerDecoration: const BoxDecoration(
                  color: Color(0xFFDB2777),
                  shape: BoxShape.circle,
                ),
              ),
              headerStyle: const HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Color(0xFF1E1B4B),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Tarefas em ${_formatarDataCurta(_selectedDay)}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E1B4B),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${listaExibida.length} item(ns)',
                    style: const TextStyle(
                      color: Color(0xFF047857),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: listaExibida.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.event_available_rounded,
                          size: 54,
                          color: Colors.purple.shade200,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Nenhuma tarefa neste dia.',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Toque em "Nova Tarefa" para adicionar.',
                          style: TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 84),
                    itemCount: listaExibida.length,
                    itemBuilder: (context, index) {
                      final tarefa = listaExibida[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: tarefa.concluida
                                ? const Color(0xFF10B981).withValues(alpha: 0.4)
                                : const Color(0xFFDB2777).withValues(alpha: 0.35),
                          ),
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: tarefa.concluida,
                            activeColor: const Color(0xFF10B981),
                            onChanged: (val) => _alternarConclusao(tarefa, val),
                          ),
                          title: Text(
                            tarefa.titulo,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: tarefa.concluida
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: tarefa.concluida
                                  ? Colors.grey
                                  : const Color(0xFF1E1B4B),
                            ),
                          ),
                          subtitle: Text(
                            tarefa.concluida ? 'Concluída' : 'Pendente',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: tarefa.concluida
                                  ? const Color(0xFF059669)
                                  : const Color(0xFFDB2777),
                            ),
                          ),
                          trailing: IconButton(
                            tooltip: 'Remover tarefa',
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              color: Color(0xFFEF4444),
                            ),
                            onPressed: () => _removerTarefa(tarefa.id),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
