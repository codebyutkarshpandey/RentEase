<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<div class="sidebar">
	<a href="/" class="brand-side"><i class="fa-solid fa-house"></i> RentEase</a>

	<a href="/renter/dashboard" class="menu-link ${param.active == 'dashboard' ? 'active' : ''}"><i class="fa-solid fa-gauge"></i> Dashboard</a>
	<a href="/renter/properties" class="menu-link ${param.active == 'properties' ? 'active' : ''}"><i class="fa-solid fa-building"></i> Browse Properties</a>
	<a href="/renter/saved-properties" class="menu-link ${param.active == 'saved' ? 'active' : ''}"><i class="fa-solid fa-heart"></i> Saved Properties</a>
	<a href="/renter/bookings" class="menu-link ${param.active == 'bookings' ? 'active' : ''}"><i class="fa-solid fa-calendar-check"></i> My Bookings</a>
	<a href="/renter/leases" class="menu-link ${param.active == 'leases' ? 'active' : ''}"><i class="fa-solid fa-file-contract"></i> Lease Agreements</a>
	<a href="/messages" class="menu-link ${param.active == 'messages' ? 'active' : ''}"><i class="fa-solid fa-comments"></i> Messages</a>
	<a href="/profile" class="menu-link ${param.active == 'profile' ? 'active' : ''}"><i class="fa-solid fa-user"></i> My Profile</a>
	<a href="/logout" class="menu-link"><i class="fa-solid fa-right-from-bracket"></i> Logout</a>

	<div class="user-box">
		<b>${sessionScope.loggedUser.fullName}</b><br> Renter
	</div>
</div>
