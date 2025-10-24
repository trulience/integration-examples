# HTML Integration Examples

Pure HTML/JavaScript examples for embedding Trulience Avatars without build tools or frameworks.

## Examples

This directory contains five different integration patterns:

### Basic Examples
- **`avatar-auto-load.html`** - Avatar that automatically loads and starts on page load
- **`iframe.html`** - Basic iframe-based integration
- **`no-iframe.html`** - Direct integration without iframe

### Digital Human (DH) Examples
- **`iframe-dh.html`** - iFrame integration with Digital Human features
- **`no-iframe-dh.html`** - Direct integration with Digital Human features

## Setup

1. Update the HTML file with your credentials:
   - Replace `your_avatar_id` with your Trulience avatar ID
   - Replace `your_token` with your Trulience authentication token

2. Serve the HTML files using a local web server:

```bash
# Using Python 3
python -m http.server 8000

# Using Node.js http-server
npx http-server
```

3. Open the example in your browser:
   - http://localhost:8000/avatar-auto-load.html
   - http://localhost:8000/iframe.html
   - etc.

**Note:** These examples require valid Trulience credentials. Get your token and avatar ID from your account at [trulience.com](https://www.trulience.com).

## Use Cases

These examples are ideal for:
- Quick prototyping and testing
- Learning the Trulience SDK API
- Integrating avatars into existing static websites
- Understanding the difference between iframe and direct embedding approaches
