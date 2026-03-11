
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/game_provider.dart';
import '../screens/hub/hub_screen.dart';
import '../screens/messages/messages_screen.dart';
import '../screens/messages/thread_screen.dart';
import '../screens/photos/photos_screen.dart';
import '../screens/photos/photo_viewer_screen.dart';
import '../screens/files/files_screen.dart';
import '../screens/files/file_viewer_screen.dart';
import '../screens/interrogation/interrogation_screen.dart';
import '../screens/accusation/accusation_screen.dart';
import '../screens/game_over/game_over_screen.dart';
import '../screens/episode_complete/episode_complete_screen.dart';
import '../screens/hub/intro_screen.dart';
import '../screens/login/login_screen.dart';
import '../screens/notes/notes_screen.dart';
import '../screens/map/map_screen.dart';
import '../screens/store/store_screen.dart';
import '../screens/contacts/contacts_screen.dart';
import '../screens/contacts/suspect_profile_screen.dart';
import '../screens/hub/evidence_detail_screen.dart';
import '../screens/files/decryption_screen.dart';
import '../screens/interrogation/interrogation_history_screen.dart';
import '../screens/messages/secure_comms_screen.dart';
import '../screens/hub/season_teaser_screen.dart';


final routerProvider = Provider<GoRouter>((ref) {
  final gameState = ref.watch(gameProvider);
  return GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      if (gameState.phase == GamePhase.complete &&
          !state.matchedLocation.startsWith('/episode-complete')) {
        return '/episode-complete';
      }
      if (gameState.phase == GamePhase.gameOver &&
          !state.matchedLocation.startsWith('/game-over')) {
        return '/game-over';
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/intro', builder: (_, __) => const IntroScreen()),
      GoRoute(path: '/hub', builder: (_, __) => const HubScreen()),
      GoRoute(path: '/messages', builder: (_, __) => const MessagesScreen()),
      GoRoute(
        path: '/messages/:threadId',
        builder: (_, state) => ThreadScreen(threadId: state.pathParameters['threadId']!),
      ),
      GoRoute(path: '/photos', builder: (_, __) => const PhotosScreen()),
      GoRoute(
        path: '/photos/:photoId',
        builder: (_, state) => PhotoViewerScreen(photoId: state.pathParameters['photoId']!),
      ),
      GoRoute(path: '/files', builder: (_, __) => const FilesScreen()),
      GoRoute(
        path: '/files/:fileId',
        builder: (_, state) => FileViewerScreen(fileId: state.pathParameters['fileId']!),
      ),
      GoRoute(path: '/notes', builder: (_, __) => const NotesScreen()),
      GoRoute(path: '/map', builder: (_, __) => const MapScreen()),
      GoRoute(path: '/store', builder: (_, __) => const StoreScreen()),
      GoRoute(path: '/contacts', builder: (_, __) => const ContactsScreen()),
      GoRoute(
        path: '/contacts/:suspectId',
        builder: (_, state) => SuspectProfileScreen(suspectId: state.pathParameters['suspectId']!),
      ),
      GoRoute(
        path: '/interrogation/:suspectId',
        builder: (_, state) => InterrogationScreen(suspectId: state.pathParameters['suspectId']!),
      ),
      GoRoute(path: '/accusation', builder: (_, __) => const AccusationScreen()),
      GoRoute(path: '/episode-complete', builder: (_, __) => const EpisodeCompleteScreen()),
      GoRoute(
        path: '/evidence/:clueId',
        builder: (_, state) => EvidenceDetailScreen(clueId: state.pathParameters['clueId']!),
      ),
      GoRoute(
        path: '/decryption/:fileId',
        builder: (_, state) => DecryptionScreen(fileId: state.pathParameters['fileId']!),
      ),
      GoRoute(path: '/interrogation-history', builder: (_, __) => const InterrogationHistoryScreen()),
      GoRoute(path: '/secure-comms', builder: (_, __) => const SecureCommsScreen()),
      GoRoute(path: '/teasers', builder: (_, __) => const SeasonTeaserScreen()),
      GoRoute(path: '/game-over', builder: (_, __) => const GameOverScreen()),

    ],
  );
});
