document.addEventListener("spree:load", function() {
  tinymce.remove(); // Required for spree:load

  tinymce.init({
    selector: '.spree-rte',
    plugins: 'image,table,code,link,lists,table',
    menubar: false,
    toolbar: 'undo redo | bold italic link | bullist numlist | forecolor backcolor | fontfamily fontsize | styles | alignleft aligncenter alignright alignjustify | outdent indent | table image | code ',
    images_upload_url: '/tinymce_assets',
    convert_urls: false
  });
});
