// The button shows a live clock until a name is submitted; clicking it clears the name.
let username = '';

function renderUsernameBtn() {
    const usernameBtn = document.getElementById('usernameBtn');
    usernameBtn.textContent = username || 'Time: ' + new Date().toLocaleTimeString();
    usernameBtn.title = username ? 'Click to clear your name' : 'Current time';
}

document.addEventListener('DOMContentLoaded', function() {
    renderUsernameBtn();
    setInterval(renderUsernameBtn, 1000);
});

function handleSubmit(event) {
    event.preventDefault();
    username = document.getElementById('name').value.trim();
    renderUsernameBtn();
}

function usernameBtnClicked(event) {
    username = '';
    renderUsernameBtn();
}

function fetchData(event) {
    let headersText = '';
    document.getElementById('responseData').value = '';
    fetch('/api/hello')
        .then(response => {
            response.headers.forEach((value, key) => {
                headersText += `${key}: ${value}` + '\n';
            });
            return response.json();
        })
        .then(data => {
            headersText += JSON.stringify(data, null, 2);
        })
        .catch(error => {
            headersText += '\nError: ' + error.message;
        })
        .finally(() => {
            console.log(headersText);
            document.getElementById('responseData').value = headersText;
        });
}
