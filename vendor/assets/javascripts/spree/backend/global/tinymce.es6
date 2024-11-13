document.addEventListener("spree:load", function() {
  tinymce.remove(); // Required for spree:load

  tinymce.init({
    selector: '.spree-rte',
    plugins: 'image,table,code,link,lists,table',
    menubar: false,
    toolbar: 'undo redo | bold italic link | bullist numlist | forecolor backcolor | fontfamily fontsize | styles | ' +
      'alignleft aligncenter alignright alignjustify | outdent indent | table image uploadpdf | code',
    images_upload_url: '/tinymce_assets',
    images_upload_credentials: true,
    convert_urls: false,
    setup: function (editor) {
      editor.ui.registry.addButton('uploadpdf', {
        text: 'PDF',
        onAction: function () {
          const input = document.createElement('input');
          input.type = 'file';
          input.accept = '.pdf';

          input.onchange = function () {
            const file = input.files[0];
            const formData = new FormData();
            formData.append('file', file);

            fetch('/tinymce_assets', { method: 'POST', credentials: 'same-origin', body: formData}).
              then(response => response.json()).
              then(data => { editor.insertContent(`<a href="${data.location}" target="_blank">${file.name}</a>`); }).
              catch(error => { alert('Failed to upload PDF. Please try again.'); });
          };

          input.click();
        }
      });
    }
  });
});
