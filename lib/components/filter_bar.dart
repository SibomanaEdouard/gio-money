import 'package:flutter/material.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;

    return Wrap(
      spacing: isMobile ? 6 : 8,
      runSpacing: isMobile ? 6 : 8,
      alignment: isMobile ? WrapAlignment.center : WrapAlignment.end,
      children: [
        SizedBox(
          width: isMobile
              ? MediaQuery.of(context).size.width * 0.85
              : (MediaQuery.of(context).size.width > 800 ? 200 : 150),
          height: isMobile ? 45 : 50,
          child: TextField(
            decoration: InputDecoration(
              hintText: 'TRX No.',
              hintStyle: TextStyle(fontSize: isMobile ? 14 : 16),
              suffixIcon: Container(
                width: isMobile ? 45 : 50,
                height: isMobile ? 45 : 50,
                decoration: const BoxDecoration(
                  color: Colors.lightBlue,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(4),
                    bottomRight: Radius.circular(4),
                  ),
                ),
                child: Icon(
                  Icons.search,
                  color: Colors.white,
                  size: isMobile ? 20 : 24,
                ),
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(color: Color(0xFFE0E0E0)),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 12,
                vertical: isMobile ? 6 : 8,
              ),
            ),
            style: TextStyle(fontSize: isMobile ? 14 : 16),
          ),
        ),
        if (!isMobile)
          SizedBox(
            width: MediaQuery.of(context).size.width > 800 ? 250 : 180,
            height: 50,
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'Start Date - End Date',
                suffixIcon: Container(
                  width: 50,
                  height: 50,
                  decoration: const BoxDecoration(
                    color: Colors.lightBlue,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(4),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  child: const Icon(Icons.calendar_today, color: Colors.white),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
          ),
        // Mobile-specific date filter
        if (isMobile)
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.85,
            height: 45,
            child: TextField(
              readOnly: true,
              decoration: InputDecoration(
                hintText: 'Date Range',
                hintStyle: const TextStyle(fontSize: 14),
                suffixIcon: Container(
                  width: 45,
                  height: 45,
                  decoration: const BoxDecoration(
                    color: Colors.lightBlue,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(4),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  child: const Icon(
                    Icons.calendar_today,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                enabledBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  borderSide: BorderSide(color: Color(0xFFE0E0E0)),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ),
        SizedBox(
          width: isMobile ? MediaQuery.of(context).size.width * 0.85 : 150,
          height: isMobile ? 45 : 50,
          child: DropdownButtonFormField<String>(
            decoration: InputDecoration(
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(color: Color(0xFFE0E0E0)),
              ),
              focusedBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(4)),
                borderSide: BorderSide(color: Color(0xFFE0E0E0)),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 12,
                vertical: isMobile ? 6 : 8,
              ),
            ),
            style: TextStyle(fontSize: isMobile ? 14 : 16),
            value: 'All Accounts',
            items: const [
              DropdownMenuItem(
                value: 'All Accounts',
                child: Text('All Accounts'),
              ),
              DropdownMenuItem(value: 'Bank A', child: Text('Bank A')),
              DropdownMenuItem(value: 'Bank B', child: Text('Bank B')),
            ],
            onChanged: (value) {},
          ),
        ),
      ],
    );
  }
}
