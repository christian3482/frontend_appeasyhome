import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/api_service.dart';

final propiedadesProvider =
    StateNotifierProvider<PropiedadesNotifier, PropiedadesState>(
  (ref) => PropiedadesNotifier()..load(),
);

/// 🔥 STATE PRO
class PropiedadesState {
  final List<Map<String, dynamic>> propiedades;
  final bool loading;

  PropiedadesState({
    required this.propiedades,
    required this.loading,
  });

  factory PropiedadesState.initial() {
    return PropiedadesState(
      propiedades: [],
      loading: true,
    );
  }

  PropiedadesState copyWith({
    List<Map<String, dynamic>>? propiedades,
    bool? loading,
  }) {
    return PropiedadesState(
      propiedades: propiedades ?? this.propiedades,
      loading: loading ?? this.loading,
    );
  }
}

class PropiedadesNotifier extends StateNotifier<PropiedadesState> {
  PropiedadesNotifier() : super(PropiedadesState.initial());

  /// 🔄 CARGAR
  Future<void> load() async {
    try {
      state = state.copyWith(loading: true);

      final data = await ApiService.getPropiedades();

      final lista = List<Map<String, dynamic>>.from(data)
          .where((p) => p["publicado"] == true)
          .toList();

      state = state.copyWith(
        propiedades: lista,
        loading: false,
      );
    } catch (e) {
      state = state.copyWith(
        propiedades: [],
        loading: false,
      );
    }
  }

  /// 🗑 ELIMINAR
  Future<void> eliminar(String id) async {
    await ApiService.eliminarPropiedad(id);

    final nuevaLista = state.propiedades
        .where((p) => p["id"].toString() != id)
        .toList();

    state = state.copyWith(propiedades: nuevaLista);
  }

  /// ❤️ FAVORITO
  Future<void> toggleFavorito(String id) async {
    await ApiService.toggleFavorito(id);

    final nuevaLista = state.propiedades.map((p) {
      if (p["id"].toString() == id) {
        return {
          ...p,
          "esFavorito": !(p["esFavorito"] ?? false),
        };
      }
      return p;
    }).toList();

    state = state.copyWith(propiedades: nuevaLista);
  }
}