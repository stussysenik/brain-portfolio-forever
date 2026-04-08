import { fail, redirect } from '@sveltejs/kit';
import type { Actions } from './$types';

export const actions: Actions = {
	default: async ({ request, cookies }) => {
		const data = await request.formData();
		const password = data.get('password');

		const APP_PASSWORD = process.env.APP_PASSWORD || 'surgical-utility-2026';

		if (password === APP_PASSWORD) {
			cookies.set('session', 'active', {
				path: '/',
				httpOnly: true,
				sameSite: 'strict',
				secure: process.env.NODE_ENV === 'production',
				maxAge: 60 * 60 * 24 * 7 // 1 week
			});
			throw redirect(303, '/');
		}

		return fail(401, { message: 'INVALID_CREDENTIALS' });
	}
};
