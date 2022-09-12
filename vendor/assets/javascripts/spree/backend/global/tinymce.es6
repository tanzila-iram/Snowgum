document.addEventListener("spree:load", function() {
  tinymce.remove(); // Required for spree:load

  tinymce.init({
    selector: '.spree-rte',
    plugins: 'image,table,code,link,table',
    menubar: false,
    toolbar: 'undo redo | styleselect | bold italic link forecolor backcolor | alignleft aligncenter alignright alignjustify | table | bullist numlist outdent indent | image | code ',
    images_upload_url: '/tinymce_assets',
    images_upload_credentials: true
  });
});
