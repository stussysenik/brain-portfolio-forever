<script lang="ts">
	import { enhance } from '$app/forms';
	let { form } = $props();
</script>

<main class="login-root">
	<div class="auth-box">
		<header class="header">
			<div class="title">SECURE_GATE // v1.0.0</div>
			<div class="status">• LOCKED</div>
		</header>
		
		<form method="POST" use:enhance class="body">
			<div class="input-wrapper">
				<span class="label">ACCESS_TOKEN></span>
				<input 
					type="password" 
					name="password" 
					placeholder="ENTER PASSWORD..." 
					autocomplete="current-password"
					required
					autofocus 
				/>
			</div>
			
			{#if form?.message}
				<div class="error-msg">{form.message}</div>
			{/if}
			
			<button type="submit" class="submit-btn">DECODE_AND_AUTHORIZE</button>
		</form>
		
		<footer class="footer">
			AWAITING ARCHITECTURAL AUTHORIZATION
		</footer>
	</div>
</main>

<style>
	.login-root {
		width: 100vw;
		height: 100vh;
		display: flex;
		justify-content: center;
		align-items: center;
		background: #000000;
		color: #FFFFFF;
		font-family: 'JetBrains Mono', monospace;
	}

	.auth-box {
		width: 400px;
		border: 1px solid #333333;
		background: #000000;
	}

	.header {
		padding: 12px 15px;
		border-bottom: 1px solid #333333;
		display: flex;
		justify-content: space-between;
		align-items: center;
		background: #111111;
	}

	.title {
		font-size: 10px;
		font-weight: 700;
		letter-spacing: 0.1em;
	}

	.status {
		font-size: 9px;
		color: #FF3300;
	}

	.body {
		padding: 30px;
		display: flex;
		flex-direction: column;
		gap: 20px;
	}

	.input-wrapper {
		display: flex;
		flex-direction: column;
		gap: 8px;
	}

	.label {
		font-size: 10px;
		color: #666666;
	}

	input {
		background: transparent;
		border: none;
		border-bottom: 1px solid #333333;
		color: #FFFFFF;
		font-family: inherit;
		font-size: 14px;
		padding: 8px 0;
		outline: none;
	}

	input:focus {
		border-color: #FFFFFF;
	}

	.submit-btn {
		background: #FFFFFF;
		color: #000000;
		border: none;
		padding: 12px;
		font-family: inherit;
		font-size: 11px;
		font-weight: 700;
		cursor: pointer;
		transition: opacity 0.2s;
	}

	.submit-btn:hover {
		opacity: 0.9;
	}

	.error-msg {
		font-size: 10px;
		color: #FF3300;
		text-align: center;
		font-weight: 700;
	}

	.footer {
		padding: 12px;
		border-top: 1px solid #333333;
		text-align: center;
		font-size: 9px;
		color: #444444;
	}
</style>
