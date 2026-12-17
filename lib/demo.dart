// Demo mode — ONLY for the web build on branch `demo-screens`.
// Built with: flutter build web --dart-define=DEMO=true
// Every name and number here is fake, for training slides and screenshots.
// The Android APK (branch main) never contains or uses this file.

const bool kDemo = bool.fromEnvironment('DEMO');

final Map<String, String> demoParams = Uri.base.queryParameters;

const _pharmacy = 'صيدلية تجريبية (DEMO)';

final List<Map<String, dynamic>> _products = [
  _p(1, 'مسكّن تجريبي 500 ملغ — 24 قرص', 'مورد تجريبي أ', 'medicine', 'Agent', '10+1', ['10+1', '25+3'], 5, 'top', 'عرض الأسبوع', 'اطلب 10 وخذ علبة مجاناً — عرض تجريبي'),
  _p(2, 'شراب سعال تجريبي 120 مل', 'مورد تجريبي ب', 'medicine', '', '', [], 0, 'top', '', ''),
  _p(3, 'فيتامين د تجريبي 50,000 وحدة', 'مورد تجريبي ج', 'supplement', 'Subagent', '5+1', ['5+1'], 0, 'offer', 'خصم خاص', 'أفضل سعر تجريبي لهذا الشهر'),
  _p(4, 'جهاز قياس سكر تجريبي', 'مورد تجريبي أ', 'device', 'Agent', '3+1', ['3+1'], 10, 'offer', 'جهاز + 50 شريحة', 'عرض استبدال جهازك القديم — تجريبي'),
  _p(5, 'كريم مرطّب تجريبي 50 غم', 'مورد تجريبي د', 'care', '', '', [], 0, 'new', 'جديد', ''),
  _p(6, 'حليب أطفال تجريبي 400 غم', 'مورد تجريبي ب', 'baby', '', '12+1', ['12+1'], 0, 'new', 'جديد', ''),
  _p(7, 'مضاد حيوي تجريبي 1 غم — 14 قرص', 'مورد تجريبي ج', 'medicine', '', '', [], 0, 'top', '', ''),
  _p(8, 'أوميغا 3 تجريبي — 60 كبسولة', 'مورد تجريبي د', 'supplement', 'Agent', '6+1', ['6+1', '12+3'], 0, 'new', 'جديد', ''),
  _p(9, 'شرائط فحص تجريبية — 50 شريحة', 'مورد تجريبي أ', 'device', 'Agent', '', [], 0, 'top', '', ''),
  _p(10, 'شامبو أطفال تجريبي 200 مل', 'مورد تجريبي ب', 'baby', '', '', [], 0, 'offer', 'هدية', 'مع كل كرتونة هدية تجريبية'),
];

// Prices are deliberately unrealistic (very large / very small) so nobody mistakes them for real ones.
const _prices = [9999.999, 0.111, 8888.888, 77777.777, 0.222, 6666.666, 0.333, 5555.555, 44444.444, 0.444];

Map<String, dynamic> _p(int id, String name, String vendor, String cat, String type, String bonus, List<String> steps,
        double bd, String list, String label, String promo) =>
    {
      'id': id,
      'name': name,
      'vendor': vendor,
      'hot': id % 3 == 1,
      'bonus': bonus,
      'batch_exp': 'DEMO-00$id · 12/2099',
      'price': _prices[id - 1],
      'tax': id % 2 == 0 ? '0% O' : '16%',
      'tax_percent': id % 2 == 0 ? 0 : 16,
      'category': cat,
      'product_type': type,
      'label': label,
      'promo': promo,
      'bonus_steps': steps,
      'bonus_discount': bd,
      '_list': list,
    };

Map<String, dynamic> _clean(Map<String, dynamic> p) => Map.of(p)..remove('_list');

List<Map<String, dynamic>> _filter(Map params) {
  var items = _products;
  final list = (params['list'] ?? '').toString();
  final search = (params['search'] ?? '').toString().trim();
  final cat = (params['category'] ?? '').toString();
  final vendor = params['vendor_id'];
  if (list.isNotEmpty) items = items.where((p) => p['_list'] == list || (list == 'top' && p['hot'] == true)).toList();
  if (cat.isNotEmpty) items = items.where((p) => p['category'] == cat).toList();
  if (vendor is int && vendor > 0) items = items.where((p) => p['vendor'] == _vendors[vendor - 1]['name']).toList();
  if (params['hot'] == true) items = items.where((p) => p['hot'] == true).toList();
  if (search.isNotEmpty && !search.startsWith('#')) {
    items = items.where((p) => p['name'].toString().contains(search) || p['vendor'].toString().contains(search)).toList();
  }
  return items;
}

const _vendors = [
  {'id': 1, 'name': 'مورد تجريبي أ'},
  {'id': 2, 'name': 'مورد تجريبي ب'},
  {'id': 3, 'name': 'مورد تجريبي ج'},
  {'id': 4, 'name': 'مورد تجريبي د'},
];

final _orderLines = [
  {'product_id': 1, 'name': 'مسكّن تجريبي 500 ملغ — 24 قرص', 'qty': 10, 'price_unit': 9999.999, 'subtotal': 99999.990, 'bonus': 1},
  {'product_id': 3, 'name': 'فيتامين د تجريبي 50,000 وحدة', 'qty': 5, 'price_unit': 8888.888, 'subtotal': 44444.440, 'bonus': 1},
  {'product_id': 2, 'name': 'شراب سعال تجريبي 120 مل', 'qty': 999, 'price_unit': 0.111, 'subtotal': 110.889, 'bonus': 0},
];

const _orders = [
  {'id': 9001, 'name': 'S99901', 'date_order': '2099-01-03 09:15:00', 'amount_total': 99999.999, 'state': 'draft', 'delivery_status': '', 'invoice_ids': []},
  {'id': 9002, 'name': 'S99902', 'date_order': '2099-01-02 11:40:00', 'amount_total': 0.555, 'state': 'sale', 'delivery_status': 'pending', 'invoice_ids': []},
  {'id': 9003, 'name': 'S99903', 'date_order': '2099-01-01 08:05:00', 'amount_total': 88888.888, 'state': 'sale', 'delivery_status': 'full', 'invoice_ids': [7001]},
  {'id': 9004, 'name': 'S99904', 'date_order': '2098-12-30 13:20:00', 'amount_total': 0.777, 'state': 'cancel', 'delivery_status': '', 'invoice_ids': []},
];

const _invoices = [
  {'id': 7001, 'name': 'INV/2099/00001', 'move_type': 'out_invoice', 'invoice_date': '2099-01-01', 'invoice_date_due': '2099-03-01', 'amount_total': 88888.888, 'amount_residual': 88888.888, 'payment_state': 'not_paid'},
  {'id': 7002, 'name': 'INV/2098/00999', 'move_type': 'out_invoice', 'invoice_date': '2098-12-15', 'invoice_date_due': '2099-02-15', 'amount_total': 99999.999, 'amount_residual': 11111.111, 'payment_state': 'partial'},
  {'id': 7003, 'name': 'RINV/2098/00009', 'move_type': 'out_refund', 'invoice_date': '2098-12-10', 'invoice_date_due': '2098-12-10', 'amount_total': 0.999, 'amount_residual': 0, 'payment_state': 'paid'},
  {'id': 7004, 'name': 'INV/2098/00888', 'move_type': 'out_invoice', 'invoice_date': '2098-11-20', 'invoice_date_due': '2099-01-20', 'amount_total': 77777.777, 'amount_residual': 0, 'payment_state': 'paid'},
];

/// Answers every server call of the app with fake data.
Future<dynamic> demoRpc(String path, Map<String, dynamic> params) async {
  await Future<void>.delayed(const Duration(milliseconds: 150));
  switch (path) {
    case '/web/session/get_session_info':
      return {'uid': 1, 'partner_display_name': _pharmacy, 'name': _pharmacy};
    case '/hoot_app/otp/request':
    case '/hoot_app/track':
    case '/web/session/destroy':
    case '/my/quick_order/pricelist':
      return {};
    case '/hoot_app/meta':
      return {
        'user_name': _pharmacy,
        'pricelists': [
          {'id': 1, 'name': 'Standard'},
          {'id': 2, 'name': 'Best'},
          {'id': 3, 'name': 'Extended'},
        ],
        'vendors': _vendors,
        'categories': [
          {'key': 'medicine', 'label': 'أدوية', 'count': 99999},
          {'key': 'supplement', 'label': 'مكملات غذائية', 'count': 8888},
          {'key': 'device', 'label': 'أجهزة ومستلزمات طبية', 'count': 777},
          {'key': 'care', 'label': 'عناية وتجميل', 'count': 66},
          {'key': 'baby', 'label': 'أطفال وأمومة', 'count': 5},
        ],
        'selected_pricelist': demoParams['nopl'] == '1' ? null : 2,
      };
    case '/hoot_app/cards':
      final items = _filter(params);
      return {'items': items.map(_clean).toList(), 'count': items.length, 'has_more': false, 'has_pricelist': demoParams['nopl'] != '1'};
    case '/my/quick_order/review':
      return {'total': '99,999.999 د.أ'};
    case '/my/quick_order/submit':
      return {'url': '/my/orders/9001'};
    case '/hoot_app/order':
      final o = _orders.firstWhere((x) => x['id'] == params['order_id'], orElse: () => _orders.first);
      return {
        ...o,
        'pricelist': 'Best',
        'pricelist_id': 2,
        'amount_untaxed': 99999.999,
        'amount_tax': 0.001,
        'editable': o['state'] == 'draft',
        'invoiced': (o['invoice_ids'] as List).isNotEmpty,
        'lines': _orderLines,
        'invoices': [
          for (final i in (o['invoice_ids'] as List)) {'id': i, 'name': 'INV/2099/00001'}
        ],
      };
    case '/hoot_app/order/cancel':
    case '/hoot_app/order/update':
    case '/hoot_app/password':
    case '/hoot_app/tickets/create':
    case '/hoot_app/requests/create':
    case '/hoot_app/returns/submit':
    case '/hoot_app/appointment/book':
      return {'ok': true};
    case '/hoot_app/card':
      return {
        'name': _pharmacy,
        'rows': [
          {'label': 'رقم العميل', 'value': 'DEMO-000001'},
          {'label': 'قائمة الأسعار', 'value': 'Best'},
          {'label': 'المنطقة', 'value': 'منطقة تجريبية'},
          {'label': 'المندوب الداخلي', 'value': 'موظف تجريبي 1'},
          {'label': 'المندوب الخارجي', 'value': 'موظف تجريبي 2'},
          {'label': 'سقف الائتمان', 'value': '99,999,999.999 د.أ'},
          {'label': 'شروط الدفع', 'value': '999 يوم'},
        ],
      };
    case '/hoot_app/details':
      final closed = demoParams['closed'] == '1';
      return {
        'name': _pharmacy,
        'editable': !closed,
        'closed_message': closed ? 'تعديل البيانات مسكّر حالياً، بيفتح من 1/1/2099 لـ 7/1/2099 (رسالة تجريبية)' : '',
        'mobile': '0700000000',
        'phone': '0600000000',
        'email': 'demo@example.com',
        'city': 'مدينة تجريبية',
        'street': 'شارع تجريبي 0',
      };
    case '/hoot_app/returns':
      return {
        'reasons': [
          ['expiry', 'قرب انتهاء'],
          ['damaged', 'تالف'],
          ['wrong', 'صنف خطأ'],
        ],
        'requests': [
          {
            'name': 'RET/DEMO/001', 'state': 'draft', 'state_label': 'قيد المراجعة', 'date': '2099-01-02',
            'invoice': 'INV/2099/00001', 'invoice_id': 7001, 'reason': 'قرب انتهاء',
            'lines': [
              {'name': 'مسكّن تجريبي 500 ملغ — 24 قرص', 'qty': 999, 'batch_exp': 'DEMO-001 · 12/2099'}
            ],
          },
          {
            'name': 'RET/DEMO/000', 'state': 'rejected', 'state_label': 'مرفوض', 'date': '2098-12-20',
            'invoice': 'INV/2098/00888', 'invoice_id': 7004, 'reason': 'تالف', 'reject_reason': 'سبب رفض تجريبي',
            'lines': [
              {'name': 'شراب سعال تجريبي 120 مل', 'qty': 1, 'batch_exp': 'DEMO-002 · 12/2099'}
            ],
          },
        ],
      };
    case '/hoot_app/returns/search':
      return {
        'has_more': false,
        'rows': [
          {'id': 1, 'name': 'مسكّن تجريبي 500 ملغ — 24 قرص', 'invoice': 'INV/2099/00001', 'invoice_date': '2099-01-01', 'batch_exp': 'DEMO-001 · 12/2099', 'eligible': true, 'left': 999},
          {'id': 2, 'name': 'فيتامين د تجريبي 50,000 وحدة', 'invoice': 'INV/2098/00999', 'invoice_date': '2098-12-15', 'batch_exp': 'DEMO-003 · 12/2099', 'eligible': true, 'left': 5},
          {'id': 3, 'name': 'جهاز قياس سكر تجريبي', 'invoice': 'INV/2098/00888', 'invoice_date': '2098-11-20', 'batch_exp': 'DEMO-004 · 12/2099', 'eligible': false, 'left': 0},
        ],
      };
    case '/hoot_app/tickets':
      return {
        'tickets': [
          {'ref': '#DEMO1', 'name': 'ملاحظة تجريبية على التوصيل', 'date': '2099-01-02', 'stage': 'قيد المعالجة', 'closed': false, 'description': 'نص تجريبي لطلب دعم.'},
          {'ref': '#DEMO0', 'name': 'استفسار تجريبي عن فاتورة', 'date': '2098-12-28', 'stage': 'تم الحل', 'closed': true, 'description': 'نص تجريبي.'},
        ],
      };
    case '/hoot_app/appointments':
      return {
        'types': [
          {'id': 1, 'name': 'زيارة مندوب', 'intro': 'احجز وقت يزورك فيه المندوب بالصيدلية'},
          {'id': 2, 'name': 'يوم طبي', 'intro': 'احجز يوم طبي (فحوصات وتوعية) بصيدليتك'},
        ],
        'events': [
          {'type': 'زيارة مندوب', 'name': 'زيارة مندوب', 'start': '2099-01-05 07:00:00', 'upcoming': true},
          {'type': 'يوم طبي', 'name': 'يوم طبي', 'start': '2098-12-01 08:00:00', 'upcoming': false},
        ],
      };
    case '/hoot_app/appointment/slots':
      return {
        'days': [
          for (var d = 5; d <= 10; d++)
            {
              'date': '2099-01-${d.toString().padLeft(2, '0')}',
              'slots': [
                for (final h in ['9:00', '10:00', '11:00', '12:00', '1:00', '2:00'])
                  {'hours': h, 'datetime': '2099-01-${d.toString().padLeft(2, '0')} $h:00'}
              ],
            }
        ],
      };
    case '/hoot_app/requests':
      return {
        'items': [
          {'name': 'صنف تجريبي غير موجود 1', 'quantity': 999, 'date': '2099-01-02', 'details': 'تفاصيل تجريبية من العميل', 'state': 'new', 'state_label': 'جديد', 'note': ''},
          {'name': 'صنف تجريبي غير موجود 2', 'quantity': 5, 'date': '2099-01-01', 'details': '', 'state': 'in_progress', 'state_label': 'قيد المتابعة', 'note': 'رد تجريبي من المشتريات: نتابع مع المورد'},
          {'name': 'صنف تجريبي غير موجود 3', 'quantity': 1, 'date': '2098-12-20', 'details': '', 'state': 'available', 'state_label': 'تم توفيره', 'note': 'رد تجريبي: الصنف صار متوفر بالتطبيق'},
          {'name': 'صنف تجريبي غير موجود 4', 'quantity': 77, 'date': '2098-12-10', 'details': '', 'state': 'unavailable', 'state_label': 'غير متوفر حالياً', 'note': 'رد تجريبي: غير متوفر عند الموردين حالياً'},
        ],
      };
    case '/hoot_app/invoice/detail':
      return {
        'title': 'فاتورة',
        'name': 'INV/2099/00001',
        'currency': 'د.أ',
        'payment_state': 'غير مدفوعة',
        'header': [
          {'label': 'التاريخ', 'value': '1/1/2099'},
          {'label': 'الاستحقاق', 'value': '1/3/2099'},
          {'label': 'الطلب', 'value': 'S99903'},
          {'label': 'المندوب', 'value': 'موظف تجريبي 2'},
        ],
        'lines': [
          {'type': 'product', 'name': 'مسكّن تجريبي 500 ملغ — 24 قرص', 'qty': 10, 'price_unit': 9999.999, 'subtotal': 99999.990, 'tax': '16%', 'bonus': 1, 'bonus_discount': 0, 'discount': 0, 'batches': ['DEMO-001'], 'exps': ['12/2099']},
          {'type': 'product', 'name': 'شراب سعال تجريبي 120 مل', 'qty': 999, 'price_unit': 0.111, 'subtotal': 110.889, 'tax': '0% O', 'bonus': 0, 'bonus_discount': 5, 'discount': 0, 'batches': ['DEMO-002'], 'exps': ['12/2099']},
        ],
        'amount_untaxed': 88888.888,
        'amount_tax': 0.001,
        'amount_total': 88888.888,
        'amount_residual': 88888.888,
        'tax_groups': [
          {'name': 'ضريبة 16%', 'base': 0.111, 'amount': 0.001}
        ],
        'payments': [],
        'amount_words': 'مبلغ تجريبي كتابةً',
        'prepared_by': 'موظف تجريبي 3',
        'invoiced_by': 'موظف تجريبي 4',
      };
  }
  if (path.startsWith('/web/dataset/call_kw/')) {
    final model = path.split('/')[4];
    final dom = (((params['kwargs'] as Map?)?['domain']) as List?) ?? [];
    switch (model) {
      case 'sale.order':
        return _orders;
      case 'account.move':
        if (dom.isNotEmpty && dom.first is List && (dom.first as List).first == 'id') return [{'id': 7001}];
        return _invoices;
      case 'account.move.line':
        return [
          {'name': 'مسكّن تجريبي 500 ملغ — 24 قرص', 'quantity': 10, 'price_unit': 9999.999, 'price_subtotal': 99999.990},
        ];
      case 'sale.order.line':
        return [
          for (final l in _orderLines) {'name': l['name'], 'product_uom_qty': l['qty'], 'price_unit': l['price_unit'], 'price_subtotal': l['subtotal']}
        ];
    }
    return [];
  }
  return {};
}
