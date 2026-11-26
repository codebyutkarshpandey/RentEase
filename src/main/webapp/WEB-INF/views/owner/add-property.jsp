<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>RentEase - Add Property</title>
<link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
<link rel="stylesheet" href="/css/style.css">
</head>
<body>

	<jsp:include page="sidebar.jsp">
		<jsp:param name="active" value="add" />
	</jsp:include>

	<div class="main-content">
		<h3 class="page-title">Add New Property</h3>
		<p class="text-muted">Fill in the details below to publish a new rental listing.</p>

		<div class="stat-card">
			<form action="/owner/add-property" method="post">
				<div class="row">
					<div class="col-md-8 mb-3">
						<label class="form-label">Property Title</label>
						<input type="text" name="title" class="form-control" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Property Type</label>
						<select name="propertyType" class="form-select" required>
							<option value="Apartment">Apartment</option>
							<option value="House">House</option>
							<option value="Villa">Villa</option>
							<option value="Studio">Studio</option>
							<option value="PG">PG</option>
						</select>
					</div>
				</div>

				<div class="mb-3">
					<label class="form-label">Description</label>
					<textarea name="description" class="form-control" rows="2" required></textarea>
				</div>

				<div class="row">
					<div class="col-md-4 mb-3">
						<label class="form-label">Location / Locality</label>
						<input type="text" name="location" class="form-control" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">City</label>
						<input type="text" name="city" class="form-control" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">State</label>
						<input type="text" name="state" class="form-control" required>
					</div>
				</div>

				<div class="row">
					<div class="col-md-4 mb-3">
						<label class="form-label">Monthly Rent</label>
						<input type="number" name="monthlyRent" class="form-control" min="0" step="0.01" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Security Deposit</label>
						<input type="number" name="securityDeposit" class="form-control" min="0" step="0.01" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Rental Type</label>
						<select name="rentalType" class="form-select" required>
							<option value="Long term">Long term</option>
							<option value="Short term">Short term</option>
						</select>
					</div>
				</div>

				<div class="row">
					<div class="col-md-4 mb-3">
						<label class="form-label">Bedrooms</label>
						<input type="number" name="bedrooms" class="form-control" min="0" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Bathrooms</label>
						<input type="number" name="bathrooms" class="form-control" min="0" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Area (sq.ft)</label>
						<input type="number" name="area" class="form-control" min="0" required>
					</div>
				</div>

				<div class="row">
					<div class="col-md-4 mb-3">
						<label class="form-label">Furnished Status</label>
						<select name="furnishedStatus" class="form-select" required>
							<option value="Furnished">Furnished</option>
							<option value="Semi furnished">Semi furnished</option>
							<option value="Unfurnished">Unfurnished</option>
						</select>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Available From</label>
						<input type="date" name="availableFrom" class="form-control" required>
					</div>
					<div class="col-md-4 mb-3">
						<label class="form-label">Image URL</label>
						<input type="text" name="imageUrl" class="form-control" placeholder="https://..." required>
					</div>
				</div>

				<button type="submit" class="btn btn-green">+ Add Property</button>
				<a href="/owner/dashboard" class="btn btn-outline-secondary">Cancel</a>
			</form>
		</div>
	</div>

</body>
</html>
