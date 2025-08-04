-- Complete MySQL Database Schema for Restaurant Website
-- Fixes the foreign key constraint issue with OrderItems table

-- 1. Users Table
CREATE TABLE `Users` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `email` VARCHAR(255) NOT NULL UNIQUE,
  `password` VARCHAR(255) NOT NULL,
  `role` VARCHAR(50) NOT NULL DEFAULT 'customer',
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. Menu Table
CREATE TABLE `Menus` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `name` VARCHAR(255) NOT NULL,
  `category` VARCHAR(100) NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `description` TEXT,
  `available` BOOLEAN NOT NULL DEFAULT TRUE,
  `image` VARCHAR(500),
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 3. Orders Table
CREATE TABLE `Orders` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `userId` INT NOT NULL,
  `trackingCode` VARCHAR(50) UNIQUE,
  `status` ENUM('pending', 'confirmed', 'preparing', 'out_for_delivery', 'delivered', 'cancelled') NOT NULL DEFAULT 'pending',
  `total` DECIMAL(10,2) NOT NULL,
  `deliveryAddress` TEXT NOT NULL,
  `customerName` VARCHAR(255) NOT NULL,
  `customerPhone` VARCHAR(20) NOT NULL,
  `customerEmail` VARCHAR(255) NOT NULL,
  `orderTime` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deliveryTime` DATETIME,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`userId`) REFERENCES `Users`(`id`) ON DELETE CASCADE
);

-- 4. OrderItems Table (FIXED - removed NOT NULL constraint on menuId)
CREATE TABLE `OrderItems` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `orderId` INT NOT NULL,
  `menuId` INT NULL, -- Changed from NOT NULL to NULL to allow SET NULL
  `name` VARCHAR(255) NOT NULL,
  `quantity` INT NOT NULL,
  `price` DECIMAL(10,2) NOT NULL,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`orderId`) REFERENCES `Orders`(`id`) ON DELETE CASCADE,
  FOREIGN KEY (`menuId`) REFERENCES `Menus`(`id`) ON DELETE SET NULL
);

-- 5. Reservations Table
CREATE TABLE `Reservations` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `userId` INT NOT NULL,
  `customerName` VARCHAR(255) NOT NULL,
  `customerEmail` VARCHAR(255) NOT NULL,
  `customerPhone` VARCHAR(20) NOT NULL,
  `date` DATE NOT NULL,
  `time` TIME NOT NULL,
  `guests` INT NOT NULL,
  `status` ENUM('pending', 'confirmed', 'cancelled') NOT NULL DEFAULT 'pending',
  `specialRequests` TEXT,
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`userId`) REFERENCES `Users`(`id`) ON DELETE CASCADE
);

-- 6. Reviews Table
CREATE TABLE `Reviews` (
  `id` INT AUTO_INCREMENT PRIMARY KEY,
  `userId` INT NOT NULL,
  `rating` INT NOT NULL CHECK (rating >= 1 AND rating <= 5),
  `comment` TEXT,
  `dishName` VARCHAR(255),
  `createdAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updatedAt` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (`userId`) REFERENCES `Users`(`id`) ON DELETE CASCADE
);

-- Insert sample admin user
INSERT INTO `Users` (`name`, `email`, `password`, `role`) VALUES 
('Admin User', 'admin@wowpizza.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin');

-- Insert sample menu items
INSERT INTO `Menus` (`name`, `category`, `price`, `description`, `available`) VALUES 
('Margherita Pizza', 'Pizza', 12.99, 'Classic tomato sauce with mozzarella cheese', TRUE),
('Pepperoni Pizza', 'Pizza', 14.99, 'Spicy pepperoni with melted cheese', TRUE),
('BBQ Chicken Pizza', 'Pizza', 16.99, 'BBQ sauce with grilled chicken and onions', TRUE),
('Caesar Salad', 'Salad', 8.99, 'Fresh romaine lettuce with caesar dressing', TRUE),
('Garlic Bread', 'Sides', 4.99, 'Toasted bread with garlic butter', TRUE),
('Chocolate Lava Cake', 'Dessert', 6.99, 'Warm chocolate cake with molten center', TRUE);

-- Create indexes for better performance
CREATE INDEX idx_orders_user_id ON `Orders`(`userId`);
CREATE INDEX idx_orders_status ON `Orders`(`status`);
CREATE INDEX idx_orders_tracking_code ON `Orders`(`trackingCode`);
CREATE INDEX idx_order_items_order_id ON `OrderItems`(`orderId`);
CREATE INDEX idx_order_items_menu_id ON `OrderItems`(`menuId`);
CREATE INDEX idx_reservations_user_id ON `Reservations`(`userId`);
CREATE INDEX idx_reservations_date ON `Reservations`(`date`);
CREATE INDEX idx_reservations_status ON `Reservations`(`status`);
CREATE INDEX idx_reviews_user_id ON `Reviews`(`userId`);
CREATE INDEX idx_reviews_rating ON `Reviews`(`rating`);
CREATE INDEX idx_menus_category ON `Menus`(`category`);
CREATE INDEX idx_menus_available ON `Menus`(`available`); 