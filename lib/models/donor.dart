class Donor {
  final String name;
  final String blood;
  final String city;
  final String phone;
  bool available;
  final String lastDonation;

  Donor(
    this.name,
    this.blood,
    this.city,
    this.phone,
    this.available,
    this.lastDonation,
  );
}

final donors = <Donor>[
  Donor(
    'Areeba Amjad',
    'A+',
    'Faisalabad',
    '0300-2319200',
    true,
    '12 Aug 2026',
  ),
  Donor(
    'Tehreem Mushtaq',
    'B+',
    'Faisalabad',
    '0300-2319100',
    true,
    '05 Sep 2026',
  ),
  Donor('Uswa', 'O+', 'Faisalabad', '0300-2321500', true, '20 Jul 2026'),
  Donor('Ayesha Khan', 'AB+', 'Sialkot', '0300-2567890', false, '15 Jun 2026'),
  Donor('Bilal Ahmed', 'O-', 'Lahore', '0300-8653675', true, '01 Oct 2026'),
  Donor('Hira Shahid', 'A-', 'Islamabad', '0300-8636868', true, '28 Aug 2026'),
  Donor('Hassan Ali', 'B-', 'Peshawar', '0300-8436867', true, '10 Sep 2026'),
  Donor('Maryam Iqbal', 'AB-', 'Karachi', '0300-9636853', false, '02 May 2026'),
];
