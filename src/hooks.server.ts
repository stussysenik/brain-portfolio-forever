import { redirect, type Handle } from '@sveltejs/kit';

export const handle: Handle = async ({ event, resolve }) => {
	const session = event.cookies.get('session');
	const isPathPublic = event.url.pathname === '/login' || event.url.pathname.startsWith('/api/');

	if (!session && !isPathPublic) {
		throw redirect(303, '/login');
	}

	const response = await resolve(event);
	return response;
};
