import 'package:material_ui/material_ui.dart';

import '../../core/state/app_store_scope.dart';
import '../../core/widgets/domain_cards.dart';
import '../../core/widgets/state_view_wrapper.dart';
import '../../mock/mock_app_store.dart';
import '../../mock/models/app_models.dart';
import '../../routing/app_routes.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MockAppStore store = AppStoreScope.of(context);
    final List<Salon> favs = store.allSalons
        .where((Salon s) => store.isFavoriteSalon(s.id) && s.isVisibleInSearch)
        .toList();

    return Scaffold(
      appBar: AppBar(title: const Text('الصالونات المفضلة')),
      body: StateViewWrapper(
        isEmpty: favs.isEmpty,
        emptyIcon: Icons.favorite_border_rounded,
        emptyTitle: 'لا توجد صالونات في المفضلة',
        emptySubtitle: 'اضغط على أيقونة القلب في أي صالون لحفظه هنا للوصول السريع.',
        emptyActionLabel: 'استكشاف الصالونات',
        onEmptyAction: () =>
            Navigator.of(context).pushNamed(AppRoutes.searchSalons),
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: favs.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (_, int i) {
            final Salon salon = favs[i];
            return SalonCard(
              salon: salon,
              isFavorite: true,
              onToggleFavorite: () => store.toggleFavoriteSalon(salon.id),
              onTap: () => Navigator.of(context).pushNamed(
                AppRoutes.salonDetails,
                arguments: salon.id,
              ),
            );
          },
        ),
      ),
    );
  }
}
