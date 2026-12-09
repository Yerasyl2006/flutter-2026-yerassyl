import 'package:flutter/material.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/state/load_state.dart';
import '../../../core/widgets/state_panel.dart';
import '../models/show_item.dart';
import 'show_detail_screen.dart';
part 'show_detail_loader_state.dart';

class ShowDetailLoader extends StatefulWidget {
  const ShowDetailLoader({super.key, required this.id, required this.load});
  final int id;
  final Future<ShowItem> Function(int) load;
  @override
  State<ShowDetailLoader> createState() => _ShowDetailLoaderState();
}
