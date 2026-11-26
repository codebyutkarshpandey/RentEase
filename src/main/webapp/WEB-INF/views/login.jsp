<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Login</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>
	<div class="auth-page">
		<div class="auth-card">
			<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
			<h3 class="mt-3">Login to your account</h3>
			<p class="text-muted">Enter your e-mail and password to continue.</p>

			<c:if test="${not empty success}">
				<div class="alert alert-success">${success}</div>
			</c:if>
			<c:if test="${not empty error}">
				<div class="alert alert-danger">${error}</div>
			</c:if>

			<form action="/login" method="post">
				<div class="mb-3">
					<label class="form-label">Email Address</label>
					<input type="email" name="email" class="form-control" required>
				</div>
				<div class="mb-3">
					<label class="form-label">Password</label>
					<input type="password" name="password" class="form-control" required>
				</div>
				<button type="submit" class="btn btn-green w-100">Login</button>
			</form>

			<p class="text-center mt-3 mb-0">
				Don't have an account? <a href="/register">Register here</a>
			</p>
		</div>
	</div>
</body>
</html>
