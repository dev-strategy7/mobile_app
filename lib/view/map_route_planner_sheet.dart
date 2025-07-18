import 'package:flutter/material.dart';

class RoutePlannerSheet extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag Handle
          Container(
            width: 40,
            height: 4,
            margin: EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Colors.grey[400],
              borderRadius: BorderRadius.circular(4),
            ),
          ),

          // Transport Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildModeButton(Icons.directions_walk, "À pied", true),
              SizedBox(width: 8),
              _buildModeButton(Icons.directions_car, "Véhicule", false),
            ],
          ),

          SizedBox(height: 16),

          // Origin Input
          _buildLocationField(Icons.my_location, "Ma position"),

          SizedBox(height: 12),

          // Destination Input
          _buildLocationField(Icons.location_on, "31 Avenue Louis Wallé, 94470 Boissy-Saint-Léger"),

          SizedBox(height: 8),

          // Add step
          Row(
            children: [
              Icon(Icons.add_circle_outline, color: Colors.grey),
              SizedBox(width: 8),
              Text("Ajouter une étape", style: TextStyle(color: Colors.grey[700])),
            ],
          ),

          SizedBox(height: 16),

          // Route type selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildChoiceChip("Plus rapide", true),
              _buildChoiceChip("Plus court", false),
            ],
          ),

          SizedBox(height: 16),

          // Calculate button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 16),
                backgroundColor: Color(0xFF1EC38B), // green shade
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(32),
                ),
              ),
              child: Text("Calculer", style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton(IconData icon, String label, bool selected) {
    return Expanded(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Color(0xFF1EC38B) : Colors.grey[200],
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: selected ? Colors.white : Colors.black54),
            SizedBox(width: 8),
            Text(label, style: TextStyle(color: selected ? Colors.white : Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationField(IconData icon, String label) {
    return TextField(
      readOnly: true,
      decoration: InputDecoration(
        prefixIcon: Icon(icon),
        suffixIcon: Icon(Icons.drag_handle, color: Colors.grey),
        hintText: label,
        filled: true,
        fillColor: Color(0xFFF7F8FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 0, horizontal: 16),
      ),
    );
  }

  Widget _buildChoiceChip(String label, bool selected) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      backgroundColor: Colors.grey[200],
      selectedColor: Color(0xFF1EC38B),
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.black),
      shape: StadiumBorder(),
      onSelected: (_) {},
    );
  }
}
