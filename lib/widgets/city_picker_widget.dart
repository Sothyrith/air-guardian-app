import 'package:flutter/material.dart';

const List<String> kCambodiaProvinces = [
  'Phnom Penh',
  'Siem Reap',
  'Battambang',
  'Sihanoukville',
  'Kampong Cham',
  'Takeo',
  'Kampot',
  'Kratie',
  'Kampong Thom',
  'Kandal',
  'Prey Veng',
  'Svay Rieng',
  'Pursat',
  'Kampong Speu',
  'Kampong Chhnang',
  'Banteay Meanchey',
  'Koh Kong',
  'Mondulkiri',
  'Ratanakiri',
  'Stung Treng',
  'Kep',
  'Pailin',
  'Oddar Meanchey',
  'Preah Vihear',
  'Tboung Khmum',
];

final List<String> kSortedCambodiaProvinces =
[...kCambodiaProvinces]..sort((a, b) => a.compareTo(b));

class CityPickerWidget extends StatefulWidget {
  final String selectedCity;
  final ValueChanged<String> onCitySelected;

  const CityPickerWidget({
    super.key,
    required this.selectedCity,
    required this.onCitySelected,
  });

  @override
  State<CityPickerWidget> createState() => _CityPickerWidgetState();
}

class _CityPickerWidgetState extends State<CityPickerWidget> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;

  void _open() {
    final renderBox = context.findRenderObject() as RenderBox;
    final triggerSize = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder: (_) => _DropdownOverlay(
        layerLink: _layerLink,
        triggerWidth: triggerSize.width,
        triggerHeight: triggerSize.height,
        selectedCity: widget.selectedCity,
        onSelect: _select,
        onDismiss: _close,
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);
    setState(() => _isOpen = true);
  }

  void _close({bool updateState = true}) {
    _overlayEntry?.remove();
    _overlayEntry = null;

    if (updateState && mounted) {
      setState(() => _isOpen = false);
    } else {
      _isOpen = false;
    }
  }

  void _select(String city) {
    widget.onCitySelected(city);
    _close();
  }

  void _toggle() => _isOpen ? _close() : _open();

  @override
  void dispose() {
    _close(updateState: false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_on, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              widget.selectedCity,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: _isOpen ? 0.5 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DropdownOverlay extends StatefulWidget {
  final LayerLink layerLink;
  final double triggerWidth;
  final double triggerHeight;
  final String selectedCity;
  final ValueChanged<String> onSelect;
  final VoidCallback onDismiss;

  const _DropdownOverlay({
    required this.layerLink,
    required this.triggerWidth,
    required this.triggerHeight,
    required this.selectedCity,
    required this.onSelect,
    required this.onDismiss,
  });

  @override
  State<_DropdownOverlay> createState() => _DropdownOverlayState();
}

class _DropdownOverlayState extends State<_DropdownOverlay> {
  static const double _dropdownWidth = 340;
  static const double _itemHeight = 62.0;
  static const int _visibleCount = 8;

  final TextEditingController _searchCtrl = TextEditingController();
  late List<String> _filtered;

  @override
  void initState() {
    super.initState();
    _filtered = kSortedCambodiaProvinces;
    _searchCtrl.addListener(_onSearch);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearch() {
    final query = _searchCtrl.text.toLowerCase().trim();
    setState(() {
      _filtered = query.isEmpty
          ? kSortedCambodiaProvinces
          : kSortedCambodiaProvinces
          .where((city) => city.toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final shouldScroll = _filtered.length > _visibleCount;
    final listHeight =
    shouldScroll ? _itemHeight * _visibleCount : _filtered.length * _itemHeight;

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            onTap: widget.onDismiss,
            behavior: HitTestBehavior.opaque,
            child: const SizedBox.expand(),
          ),
        ),
        CompositedTransformFollower(
          link: widget.layerLink,
          showWhenUnlinked: false,
          offset: Offset(
            (widget.triggerWidth / 2) - (_dropdownWidth / 2),
            widget.triggerHeight + 8,
          ),
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: _dropdownWidth,
              decoration: BoxDecoration(
                color: const Color(0xFF1C1C1C),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 28,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                      child: TextField(
                        controller: _searchCtrl,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                        cursorColor: Colors.white70,
                        decoration: InputDecoration(
                          hintText: 'Search province or city...',
                          hintStyle: const TextStyle(
                            color: Color(0xFF8A8A8A),
                            fontSize: 18,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: Color(0xFF8A8A8A),
                            size: 22,
                          ),
                          filled: true,
                          fillColor: const Color(0xFF2A2A2A),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFF555555),
                              width: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(height: 1, color: const Color(0xFF4A4A4A)),
                    if (_filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          'No results found',
                          style: TextStyle(
                            color: Color(0xFF888888),
                            fontSize: 18,
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: listHeight,
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          physics: const ClampingScrollPhysics(),
                          itemCount: _filtered.length,
                          separatorBuilder: (_, __) => Container(
                            height: 1,
                            margin: const EdgeInsets.symmetric(horizontal: 30),
                            color: const Color(0xFF5A5A5A),
                          ),
                          itemBuilder: (context, index) {
                            final city = _filtered[index];
                            final isSelected = city == widget.selectedCity;

                            return InkWell(
                              onTap: () => widget.onSelect(city),
                              child: Container(
                                height: _itemHeight,
                                padding:
                                const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                                color: isSelected
                                    ? Colors.white.withOpacity(0.08)
                                    : Colors.transparent,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        city,
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? Colors.white
                                              : const Color(0xFFE5E5E5),
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
