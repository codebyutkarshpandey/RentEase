<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Register</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>
	<div class="auth-page">
		<div class="auth-card">
			<a href="/" class="brand"><i class="fa-solid fa-house"></i> RentEase</a>
			<h3 class="mt-3">Create your account</h3>
			<p class="text-muted">Fill in your details to get started.</p>

			<c:if test="${not empty error}">
				<div class="alert alert-danger">${error}</div>
			</c:if>

			<form action="/register" method="post">
				<div class="row">
					<div class="col-md-7 mb-3">
						<label class="form-label">Full Name</label>
						<input type="text" name="fullName" class="form-control" required>
					</div>
					<div class="col-md-5 mb-3">
						<label class="form-label">Phone</label>
						<input type="text" name="phone" class="form-control" pattern="[0-9]{10}" title="Enter 10 digit number" required>
					</div>
				</div>
				<div class="mb-3">
					<label class="form-label">Email Address</label>
					<input type="email" name="email" class="form-control" required>
				</div>
				<div class="mb-3">
					<label class="form-label">Password</label>
					<input type="password" name="password" class="form-control" minlength="4" required>
				</div>
				<div class="mb-3">
					<label class="form-label">I want to register as</label>
					<select name="role" class="form-select" required>
						<option value="RENTER">Renter (looking for a home)</option>
						<option value="OWNER">Property Owner (I have properties)</option>
					</select>
				</div>
				<button type="submit" class="btn btn-green w-100">Register</button>
			</form>

			<p class="text-center mt-3 mb-0">
				Already have an account? <a href="/login">Login here</a>
			</p>
		</div>
	</div>
</body>
</html>
