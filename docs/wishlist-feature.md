# Save for Later (Wishlist) Feature

## Overview

The "Save for Later" feature allows authenticated users to move items from their shopping cart to their wishlist with a single click. This improves user experience by letting customers save products for future purchase without losing them.

## User Experience

### Cart View
- Heart icon button appears in a separate "Move to Wishlist" column
- Button is red colored for visibility
- Only visible for authenticated users
- Clicking the heart moves the item to wishlist
- Success toast notification appears
- Page automatically reloads to show updated cart

### Wishlist View
- Saved items appear in the wishlist page
- Users can view all saved products
- Products can be moved back to cart or removed

## Technical Implementation

### Backend (Java/Spring Boot)

#### API Endpoint
```
POST /api/v1/cart/{code}/product/{productId}/save-for-later
```

**Parameters:**
- `code`: Shopping cart code
- `productId`: Product ID to move
- `customerId`: Customer ID (from authentication)
- `store`: Merchant store code
- `lang`: Language code

**Response:**
- Updated shopping cart (JSON)

#### Implementation Files

**1. ShoppingCartFacade.java**
```java
ReadableShoppingCart saveForLater(
    String cartCode, 
    Long productId, 
    Long customerId, 
    MerchantStore store, 
    Language language
);
```

**2. ShoppingCartFacadeImpl.java**
```java
@Override
public ReadableShoppingCart saveForLater(String cartCode, Long productId, 
        Long customerId, MerchantStore store, Language language) {
    
    // Get cart by code
    ShoppingCart cart = shoppingCartService.getByCode(cartCode, store);
    
    // Find item in cart
    ShoppingCartItem item = cart.getLineItems().stream()
        .filter(i -> i.getProduct().getId().equals(productId))
        .findFirst()
        .orElseThrow(() -> new ResourceNotFoundException("Product not in cart"));
    
    // Remove from cart
    removeShoppingCartItem(item.getId(), cartCode, store);
    
    // Add to wishlist
    wishlistService.addProduct(customerId, productId, store);
    
    // Return updated cart
    return getShoppingCart(cartCode, store, language);
}
```

**3. ShoppingCartApi.java**
```java
@PostMapping("/cart/{code}/product/{productId}/save-for-later")
public ReadableShoppingCart saveForLater(
        @PathVariable String code,
        @PathVariable Long productId,
        @RequestParam Long customerId,
        @RequestParam(defaultValue = "DEFAULT") String store,
        @RequestParam(defaultValue = "en") String lang) {
    
    MerchantStore merchantStore = merchantStoreService.getByCode(store);
    Language language = languageService.getByCode(lang);
    
    return shoppingCartFacade.saveForLater(
        code, productId, customerId, merchantStore, language
    );
}
```

#### Tests

**SaveForLaterTest.java**
```java
@Test
public void testSaveForLater() {
    // Add product to cart
    // Call saveForLater API
    // Verify product removed from cart
    // Verify product added to wishlist
}
```

### Frontend (React/Redux)

#### Redux Action

**cartActions.js**
```javascript
export const saveForLater = (cartCode, productId, customerId, defaultStore, addToast) => {
    return async (dispatch) => {
        try {
            const response = await axios.post(
                `/api/v1/cart/${cartCode}/product/${productId}/save-for-later`,
                null,
                {
                    params: {
                        customerId,
                        store: defaultStore,
                        lang: 'en'
                    }
                }
            );
            
            addToast('Product moved to wishlist', {
                appearance: 'success',
                autoDismiss: true
            });
            
            // Reload page to refresh cart
            setTimeout(() => {
                window.location.reload();
            }, 500);
            
        } catch (error) {
            addToast('Failed to move product', {
                appearance: 'error',
                autoDismiss: true
            });
        }
    };
};
```

#### Cart Component

**Cart.js**
```jsx
const Cart = ({ cart, userData, saveForLater }) => {
    const { addToast } = useToasts();
    
    const handleSaveForLater = (productId) => {
        if (!userData || !userData.id) {
            addToast('Please login to save items', { appearance: 'warning' });
            return;
        }
        
        saveForLater(
            cart.code,
            productId,
            userData.id,
            'DEFAULT',
            addToast
        );
    };
    
    return (
        <table>
            <thead>
                <tr>
                    <th>Product</th>
                    <th>Price</th>
                    <th>Quantity</th>
                    <th>Total</th>
                    {userData && <th>Move to Wishlist</th>}
                    <th>Remove</th>
                </tr>
            </thead>
            <tbody>
                {cart.items.map(item => (
                    <tr key={item.id}>
                        <td>{item.product.name}</td>
                        <td>{item.price}</td>
                        <td>{item.quantity}</td>
                        <td>{item.total}</td>
                        {userData && (
                            <td>
                                <button 
                                    onClick={() => handleSaveForLater(item.product.id)}
                                    style={{ color: 'red' }}
                                >
                                    ❤️
                                </button>
                            </td>
                        )}
                        <td>
                            <button onClick={() => removeItem(item.id)}>
                                🗑️
                            </button>
                        </td>
                    </tr>
                ))}
            </tbody>
        </table>
    );
};

const mapStateToProps = (state) => ({
    cart: state.cart,
    userData: state.auth.user
});

const mapDispatchToProps = {
    saveForLater
};

export default connect(mapStateToProps, mapDispatchToProps)(Cart);
```

#### Wishlist Component

**Wishlist.js**
```jsx
const Wishlist = ({ wishlist }) => {
    const { addToast } = useToasts();
    
    return (
        <div>
            <h2>My Wishlist</h2>
            {wishlist.items.map(item => (
                <div key={item.id}>
                    <img src={item.product.image} alt={item.product.name} />
                    <h3>{item.product.name}</h3>
                    <p>${item.product.price}</p>
                    <button onClick={() => moveToCart(item.id)}>
                        Add to Cart
                    </button>
                </div>
            ))}
        </div>
    );
};
```

## Database Schema

### Shopping Cart Item
```sql
CREATE TABLE SHOPPING_CART_ITEM (
    SHOPPING_CART_ITEM_ID BIGINT PRIMARY KEY,
    PRODUCT_ID BIGINT,
    SHOPPING_CART_ID BIGINT,
    QUANTITY INT,
    FOREIGN KEY (PRODUCT_ID) REFERENCES PRODUCT(PRODUCT_ID),
    FOREIGN KEY (SHOPPING_CART_ID) REFERENCES SHOPPING_CART(SHOPPING_CART_ID)
);
```

### Wishlist
```sql
CREATE TABLE WISHLIST (
    WISHLIST_ID BIGINT PRIMARY KEY,
    CUSTOMER_ID BIGINT,
    PRODUCT_ID BIGINT,
    CREATED_DATE TIMESTAMP,
    FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMER(CUSTOMER_ID),
    FOREIGN KEY (PRODUCT_ID) REFERENCES PRODUCT(PRODUCT_ID)
);
```

## Testing

### Manual Testing

1. **Setup**
   - Start application
   - Create user account
   - Login

2. **Add to Cart**
   - Browse products
   - Add items to cart
   - Navigate to cart page

3. **Save for Later**
   - Click heart icon on cart item
   - Verify success toast appears
   - Verify page reloads
   - Verify item removed from cart

4. **View Wishlist**
   - Navigate to wishlist page
   - Verify saved item appears
   - Verify product details are correct

### Automated Testing

```bash
# Backend tests
cd shopizer
mvn test -Dtest=SaveForLaterTest

# Frontend tests (if implemented)
cd shopizer-shop-reactjs
npm test -- Cart.test.js
```

## API Examples

### Save for Later
```bash
curl -X POST "http://localhost:8080/api/v1/cart/ABC123/product/1/save-for-later?customerId=1&store=DEFAULT&lang=en" \
  -H "Authorization: Bearer <token>"
```

### Get Cart
```bash
curl "http://localhost:8080/api/v1/cart/ABC123?store=DEFAULT&lang=en"
```

### Get Wishlist
```bash
curl "http://localhost:8080/api/v1/customer/1/wishlist?store=DEFAULT&lang=en" \
  -H "Authorization: Bearer <token>"
```

## Future Enhancements

1. **Wishlist Sharing**
   - Share wishlist via link
   - Public/private wishlist options

2. **Price Alerts**
   - Notify when wishlist item goes on sale
   - Email notifications

3. **Bulk Operations**
   - Move all cart items to wishlist
   - Move all wishlist items to cart

4. **Analytics**
   - Track most wishlisted products
   - Conversion rate from wishlist to purchase

5. **Social Features**
   - See friends' wishlists
   - Gift from wishlist

## Troubleshooting

### Item Not Moving to Wishlist
- Check user is authenticated
- Verify product exists in cart
- Check backend logs for errors
- Ensure wishlist service is enabled

### Page Not Reloading
- Check browser console for errors
- Verify Redux action completes
- Check network tab for API response

### Heart Icon Not Showing
- Verify user is logged in
- Check `userData` prop is passed
- Inspect conditional rendering logic

## Commits

- Backend: `a823684`, `ed497ca`
- Frontend: `b8796bb`
- Branches: Backend on `3.2.7`, Frontend on `main`
