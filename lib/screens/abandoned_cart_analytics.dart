import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:voice_calling_agent/controller/cart_controller.dart';

class AbandonedCartAnalytics extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Abandoned Cart Analytics"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Consumer<CartController>(
        builder: (context, controller, _) {
          final stats = controller.getAbandonedCartStats();

          return ListView(
            padding: EdgeInsets.all(16),
            children: [
              // Stats Cards
              _buildStatCard(
                "Total Abandoned Carts",
                "${stats['totalAbandoned']}",
                Icons.shopping_cart_checkout_rounded,
                Colors.orange,
              ),
              SizedBox(height: 16),
              _buildStatCard(
                "Lost Revenue",
                "₹${stats['totalValue']}",
                Icons.currency_rupee,
                Colors.red,
              ),
              SizedBox(height: 16),
              _buildStatCard(
                "Average Items per Cart",
                "${stats['averageItems'].toStringAsFixed(1)}",
                Icons.production_quantity_limits,
                Colors.blue,
              ),
              SizedBox(height: 24),

              // Reminder Logs
              Text(
                "Recent Reminders",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),

              if (controller.abandonedCartLogs.isEmpty)
                Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: Text("No abandoned cart reminders yet"),
                  ),
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: controller.abandonedCartLogs.length,
                  itemBuilder: (context, index) {
                    final log = controller.abandonedCartLogs.reversed
                        .toList()[index];
                    return Card(
                      margin: EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          child: Text("${log['reminderCount']}"),
                          backgroundColor: log['reminderCount'] == 1
                              ? Colors.green
                              : log['reminderCount'] == 2
                              ? Colors.orange
                              : Colors.red,
                        ),
                        title: Text(
                          "${log['itemCount']} items - ₹${log['totalPrice']}",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Reminder ${log['reminderCount']} - ${log['urgencyLevel']} urgency\n"
                          "${DateTime.parse(log['timestamp']).toLocal()}",
                        ),
                        trailing: IconButton(
                          icon: Icon(Icons.volume_up),
                          onPressed: () {
                            // Show details
                          },
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 30),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600)),
                Text(
                  value,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
