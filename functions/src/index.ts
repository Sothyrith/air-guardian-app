import * as admin from 'firebase-admin';

import { generateChatReply } from './chat/handleChat';

admin.initializeApp();

export { generateChatReply };

