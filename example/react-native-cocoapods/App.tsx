import { Platform } from 'react-native';
import { requestNotifications } from 'react-native-permissions';
import { Ionicons } from '@react-native-vector-icons/ionicons';
import Emarsys from '@emartech/react-native-emarsys-sdk';
import CommonApp from './common/App';

export default function App() {
  return (
    <CommonApp
      TabBarIcon={Ionicons}
      requestPushPermission={requestPushPermission}
    />
  );
}

async function requestPushPermission() {
  const { status } = await requestNotifications(['alert', 'badge', 'sound']);

  if (Platform.OS === 'android') {
    // require firebase instead of import to avoid error on iOS
    const token = await require('@react-native-firebase/messaging').default().getToken();
    await Emarsys.push.setPushToken(token);

  } else if (Platform.OS === 'ios') {
    // The push token will be set in AppDelegate's didRegisterForRemoteNotificationsWithDeviceToken, no need to get it here
  }

  return status === 'granted';
}
