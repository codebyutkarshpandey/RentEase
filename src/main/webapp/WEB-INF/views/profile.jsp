<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - My Profile</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<nav class="top-nav d-flex justify-content-between align-items-center">
		<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
		<div>
			<c:if test="${user.role == 'OWNER'}">
				<a href="/owner/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
			</c:if>
			<c:if test="${user.role == 'ADMIN'}">
				<a href="/admin/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
			</c:if>
			<c:if test="${user.role == 'RENTER'}">
				<a href="/renter/dashboard" class="me-3 text-decoration-none text-dark">Dashboard</a>
			</c:if>
			<a href="/properties" class="me-3 text-decoration-none text-dark">Properties</a>
			<a href="/logout" class="btn btn-outline-secondary btn-sm">Logout</a>
		</div>
	</nav>

	<div class="container">
		<div class="auth-card mx-auto mt-4" style="max-width: 550px;">
			<h3>${user.fullName}</h3>
			<p class="text-muted mb-1">${user.email}</p>
			<span class="tag">${user.role}</span>

			<c:if test="${not empty success}">
				<div class="alert alert-success mt-3">${success}</div>
			</c:if>
			<c:if test="${not empty error}">
				<div class="alert alert-danger mt-3">${error}</div>
			</c:if>

			<form action="/profile/update" method="post" class="mt-3">
				<div class="row">
					<div class="col-md-6 mb-3">
						<label class="form-label">Full Name</label>
						<input type="text" name="fullName" class="form-control" value="${user.fullName}" required>
					</div>
					<div class="col-md-6 mb-3">
						<label class="form-label">Phone Number</label>
						<input type="text" name="phone" class="form-control" value="${user.phone}" required>
					</div>
				</div>
				<div class="row">
					<div class="col-md-6 mb-3">
						<label class="form-label">Email Address</label>
						<input type="text" class="form-control" value="${user.email}" disabled>
					</div>
					<div class="col-md-6 mb-3">
						<label class="form-label">Role</label>
						<input type="text" class="form-control" value="${user.role}" disabled>
					</div>
				</div>
				<button type="submit" class="btn btn-green">Update Profile</button>
				<small class="text-muted ms-2">E-mail and role cannot be changed.</small>
			</form>
		</div>
	</div>
</body>
</html>
