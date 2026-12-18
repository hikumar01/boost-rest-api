const CLASS_BY_OPERATION = { INSERT: 'green-text', DELETE: 'red-text', EQUAL: 'black-text' };

// Build the diff as DOM nodes; words are user text, so they must never be parsed as HTML.
function renderDiff(result) {
    const fragment = document.createDocumentFragment();
    for (const { operation, str } of result) {
        const span = document.createElement('span');
        span.className = CLASS_BY_OPERATION[operation] || 'black-text';
        span.textContent = str;
        fragment.append(span, ' ');
    }
    return fragment;
}

async function compareStrings(event) {
    event.preventDefault();

    // innerText keeps line breaks, so words on different lines stay separate words.
    const str1 = document.getElementById('left-half').innerText;
    const str2 = document.getElementById('right-half').innerText;

    try {
        const response = await fetch('/compare', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({ str1, str2 })
        });

        if (response.ok) {
            const { result } = await response.json();
            document.getElementById('result').replaceChildren(renderDiff(result));
        } else {
            const error = await response.json().catch(() => ({}));
            alert(error.message || 'Server error, please try again later.');
        }
    } catch (error) {
        console.error('Error:', error);
    }
}
