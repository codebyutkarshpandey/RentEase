<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="sidebar">
	<a href="/" class="brand-side"><i class="fa-solid fa-house"></i> RentEase</a>

	<a href="/admin/dashboard" class="menu-link ${param.active == 'dashboard' ? 'active' : ''}"><i class="fa-solid fa-gauge"></i> Dashboard</a>
	<a href="/admin/users" class="menu-link ${param.active == 'users' ? 'active' : ''}"><i class="fa-solid fa-users"></i> Manage Users</a>
	<a href="/admin/properties" class="menu-link ${param.active == 'properties' ? 'active' : ''}"><i class="fa-solid fa-building"></i> Manage Properties</a>
	<a href="/admin/bookings" class="menu-link ${param.active == 'bookings' ? 'active' : ''}"><i class="fa-solid fa-calendar-check"></i> All Bookings</a>
	<a href="/profile" class="menu-link ${param.active == 'profile' ? 'active' : ''}"><i class="fa-solid fa-user"></i> My Profile</a>
	<a href="/logout" class="menu-link"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>

	<div class="user-box">
		<b>${sessionScope.loggedUser.fullName}</b><br> Administrator
	</div>
</div>
