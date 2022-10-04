require 'benchmark'

namespace :images do
  desc 'Loops through local image files and uploads them to configured destination, such as S3'

  task migrate: :environment do
    # Start with clean tables
    ActiveStorage::VariantRecord.delete_all
    ActiveStorage::Attachment.delete_all
    ActiveStorage::Blob.delete_all

    time = Benchmark.realtime do
      [
        # ['option_values', Spree::OptionValue, :image, :image],
        ['products', Spree::Asset, :attachment],
        # ['taxons', Spree::Taxon, :icon, :attachment]
      ].each do |array|
        folder = array[0]
        klass = array[1]
        attached = array[2]

        puts "\nProcessing folder: #{folder}"

        Dir[File.join(Rails.root, 'public', 'spree', folder, '*')].each do |dir|
          begin
            instance_id = dir.split('/').last
            instance = klass.unscoped.find(instance_id)
            file_path = Dir[File.join(dir, 'original', '*')].first
            file = File.open(file_path)
            uploaded = instance.send(attached)
            file_name = instance.send("#{attached}_file_name")
            content_type = instance.send("#{attached}_content_type")

            uploaded.purge
            uploaded.attach(io: file, filename: file_name, content_type: content_type)
            instance.save!

            puts "Processed:"
            puts "#{instance.id} | #{instance.class}"
            puts "#{file_path}\n\n"
          rescue StandardError => e
            puts "!!! Unable to process: #{dir}:"
            puts "#{e}\n\n"
          end
        end
      end
    end

    puts "\n\nTotal time: #{time.seconds.in_minutes.round} minutes"
  end
end
